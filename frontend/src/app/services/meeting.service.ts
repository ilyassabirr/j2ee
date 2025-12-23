import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { AuthService } from './auth.service';

@Injectable({
    providedIn: 'root'
})
export class MeetingService {
    private apiUrl = 'http://localhost:8080/api/v1/meetings'; // Gateway URL

    constructor(private http: HttpClient, private authService: AuthService) { }

    createMeeting(hostUsername: string): Observable<any> {
        const headers = this.getHeaders();
        return this.http.post(`${this.apiUrl}/create?hostUsername=${hostUsername}`, {}, { headers });
    }

    getMeeting(roomName: string): Observable<any> {
        const headers = this.getHeaders();
        return this.http.get(`${this.apiUrl}/${roomName}`, { headers });
    }

    // Helper to add JWT token
    private getHeaders(): HttpHeaders {
        const token = this.authService.getToken();
        return new HttpHeaders({
            'Authorization': `Bearer ${token}`
        });
    }
}
