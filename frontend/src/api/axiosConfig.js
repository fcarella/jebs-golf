import axios from 'axios';

const api = axios.create({
    baseURL: '/api' // Map with our Vite Proxy
});

// REQUEST INTERCEPTOR: Automatically attaches JWT Token
api.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('token');
        if (token) {
            config.headers['Authorization'] = `Bearer ${token}`;
        }
        return config;
    },
    (error) => Promise.reject(error)
);

// RESPONSE INTERCEPTOR: Graceful Expiration Redirects
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response && (error.response.status === 401 || error.response.status === 403)) {
            localStorage.removeItem('token');
            window.location.href = '/?expired=true';
        }
        return Promise.reject(error);
    }
);

export default api;
