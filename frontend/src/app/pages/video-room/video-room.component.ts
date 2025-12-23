import { Component, OnInit, AfterViewInit, OnDestroy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, Router } from '@angular/router';
import { AuthService } from '../../services/auth.service';

declare var JitsiMeetExternalAPI: any;

@Component({
    selector: 'app-video-room',
    standalone: true,
    imports: [CommonModule],
    templateUrl: './video-room.component.html',
    styleUrl: './video-room.component.css'
})
export class VideoRoomComponent implements OnInit, AfterViewInit, OnDestroy {
    roomName: string = '';
    domain: string = 'meet.jit.si';
    api: any;
    user: any;
    isAudioOnly: boolean = false;

    // For native screen recording
    mediaRecorder: any;
    recordedChunks: any[] = [];

    constructor(
        private route: ActivatedRoute,
        private router: Router,
        private authService: AuthService
    ) { }

    joinTime: number = 0;

    ngOnInit(): void {
        this.joinTime = Date.now();
        this.roomName = this.route.snapshot.paramMap.get('roomName') || '';
        this.user = {
            name: this.authService.getUsername() || 'Guest'
        };

        // Check if audio only mode is requested (e.g. via query params or route data)
        // For now, let's assume dashboard passes a query param
        this.route.queryParams.subscribe(params => {
            this.isAudioOnly = params['audioOnly'] === 'true';
        });
    }

    ngAfterViewInit(): void {
        if (this.roomName) {
            this.loadJitsiScript();
        }
    }

    loadJitsiScript() {
        const options = {
            roomName: this.roomName,
            width: '100%',
            height: '100%',
            configOverwrite: {
                startWithAudioMuted: false,
                startWithVideoMuted: this.isAudioOnly,
                enableClosePage: false,
                enableWelcomePage: false,
                // Local recording configuration for public jitsi
                localRecording: {
                    disable: false,
                    notifyAllParticipants: true
                },
                // Disable file recording to avoid confusion if it's restricted
                fileRecordingsEnabled: false
            },
            interfaceConfigOverwrite: {
                // Ensure localrecording is in the toolbar
                TOOLBAR_BUTTONS: [
                    'microphone', 'camera', 'closedcaptions', 'desktop', 'fullscreen',
                    'fodeviceselection', 'hangup', 'profile', 'chat', 'recording',
                    'livestreaming', 'etherpad', 'sharedvideo', 'settings', 'raisehand',
                    'videoquality', 'filmstrip', 'invite', 'feedback', 'stats', 'shortcuts',
                    'tileview', 'videobackgroundblur', 'download', 'help', 'mute-everyone',
                    'security', 'localrecording'
                ]
            },
            parentNode: document.querySelector('#jitsi-iframe'),
            userInfo: {
                displayName: this.user.name
            }
        };

        this.api = new JitsiMeetExternalAPI(this.domain, options);

        this.api.addEventListeners({
            readyToClose: this.handleClose,
            videoConferenceLeft: this.handleClose
        });
    }

    handleClose = (event?: any) => {
        // Safety buffer: ignore "left" events in the first 5 seconds to prevent startup kicks
        if (Date.now() - this.joinTime < 5000) {
            console.warn("Ignoring early close event:", event);
            return;
        }

        console.log("Jitsi: Call ended or left", event);
        this.router.navigate(['/dashboard']);
    }

    handleManualLeave() {
        console.log("Manual leave requested");
        // Force navigate unconditionally
        this.router.navigate(['/dashboard']);
    }

    async startLocalRecording() {
        try {
            const stream = await navigator.mediaDevices.getDisplayMedia({
                video: true,
                audio: true // Optional: capture system audio
            });

            this.mediaRecorder = new MediaRecorder(stream, { mimeType: 'video/webm; codecs=vp9' });
            this.recordedChunks = [];

            this.mediaRecorder.ondataavailable = (event: any) => {
                if (event.data.size > 0) {
                    this.recordedChunks.push(event.data);
                }
            };

            this.mediaRecorder.onstop = () => {
                const blob = new Blob(this.recordedChunks, {
                    type: 'video/webm'
                });
                const url = URL.createObjectURL(blob);
                const a = document.createElement('a');
                document.body.appendChild(a);
                a.style.display = 'none';
                a.href = url;
                a.download = `recording-${new Date().toISOString()}.webm`;
                a.click();
                window.URL.revokeObjectURL(url);

                // Stop all tracks to clear the sharing indicator
                stream.getTracks().forEach(track => track.stop());
            };

            this.mediaRecorder.start();
            console.log("Screen recording started locally.");

        } catch (err) {
            console.error("Error starting screen recording:", err);
            alert("Could not start screen recording. Check permissions.");
        }
    }

    stopLocalRecording() {
        if (this.mediaRecorder && this.mediaRecorder.state !== 'inactive') {
            this.mediaRecorder.stop();
            console.log("Screen recording stopped.");
        }
    }

    ngOnDestroy(): void {
        if (this.api) {
            this.api.dispose();
        }
    }
}
