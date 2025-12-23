import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { AuthService } from '../../services/auth.service';
import { Router } from '@angular/router';

@Component({
    selector: 'app-login',
    standalone: true,
    imports: [CommonModule, FormsModule],
    templateUrl: './login.component.html',
    styleUrl: './login.component.css'
})
export class LoginComponent {
    credentials = { username: '', password: '' };

    constructor(private authService: AuthService, private router: Router) { }

    login() {
        this.authService.login(this.credentials).subscribe({
            next: (res) => {
                console.log('Login successful');
                this.router.navigate(['/dashboard']);
            },
            error: (err) => {
                console.error('Login failed', err);
                const errorMessage = err.error && typeof err.error === 'string'
                    ? err.error
                    : `Error: ${err.statusText || 'Unknown'} (${err.status})\nDetails: ${JSON.stringify(err.error)}`;
                alert(errorMessage);
            }
        });
    }

    goToRegister() {
        this.router.navigate(['/register']);
    }
}
