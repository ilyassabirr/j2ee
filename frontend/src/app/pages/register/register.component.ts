import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { AuthService } from '../../services/auth.service';
import { Router } from '@angular/router';

@Component({
    selector: 'app-register',
    standalone: true,
    imports: [CommonModule, FormsModule],
    templateUrl: './register.component.html',
    styleUrl: './register.component.css'
})
export class RegisterComponent {
    user = { username: '', email: '', password: '' };

    constructor(private authService: AuthService, private router: Router) { }

    register() {
        this.authService.register(this.user).subscribe({
            next: (res) => {
                console.log('Register successful');
                this.router.navigate(['/dashboard']);
            },
            error: (err) => {
                console.error('Register failed', err);
                const errorMessage = err.error && typeof err.error === 'string'
                    ? err.error
                    : `Error: ${err.statusText || 'Unknown'} (${err.status})\nDetails: ${JSON.stringify(err.error)}`;
                alert(errorMessage);
            }
        });
    }

    goToLogin() {
        this.router.navigate(['/login']);
    }
}
