import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { MeetingService } from '../../services/meeting.service';
import { FormsModule } from '@angular/forms';

@Component({
    selector: 'app-dashboard',
    standalone: true,
    imports: [CommonModule, FormsModule],
    templateUrl: './dashboard.component.html',
    styleUrl: './dashboard.component.css'
})
export class DashboardComponent {
    username: string | null = '';
    roomNameInput: string = '';

    constructor(
        private authService: AuthService,
        private meetingService: MeetingService,
        private router: Router
    ) {
        this.username = this.authService.getUsername();
    }

    logout() {
        this.authService.logout();
        this.router.navigate(['/login']);
    }

    createMeeting(audioOnly: boolean = false) {
        if (this.username) {
            this.meetingService.createMeeting(this.username).subscribe({
                next: (res) => {
                    console.log('Meeting created', res);
                    this.router.navigate(['/room', res.roomName], { queryParams: { audioOnly: audioOnly } });
                },
                error: (err) => {
                    console.error('Create meeting error:', err);
                    const errorMessage = err.error && typeof err.error === 'string'
                        ? err.error
                        : `Error creating meeting: ${err.statusText || 'Unknown'} (${err.status})\nDetails: ${JSON.stringify(err.error)}`;
                    alert(errorMessage);
                }
            });
        }
    }

    joinMeeting() {
        if (this.roomNameInput) {
            this.router.navigate(['/room', this.roomNameInput]);
        }
    }
}
