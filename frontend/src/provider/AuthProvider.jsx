import { createContext, useContext, useEffect, useMemo, useState } from "react";

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
    const [token, setToken_] = useState(localStorage.getItem("token"));

    // Decodes the standard 'sub' claim (Subject) from the JWT to get the username
    const username = useMemo(() => {
        if (!token) return '';
        try {
            const payload = JSON.parse(window.atob(token.split('.')[1]));
            return payload.sub; // Extracts authenticated username
        } catch (e) { return ''; }
    }, [token]);

    // Decodes the 'scope' claim to find ROLE_ADMIN
    const isAdmin = useMemo(() => {
        if (!token) return false;
        try {
            const payload = JSON.parse(window.atob(token.split('.')[1]));
            return payload.scope && payload.scope.includes("ROLE_ADMIN");
        } catch (e) { return false; }
    }, [token]);

    const setToken = (newToken) => {
        setToken_(newToken);
        if (newToken) {
            localStorage.setItem("token", newToken);
        } else {
            localStorage.removeItem("token");
        }
    };

    const contextValue = useMemo(() => ({
        token,
        username,
        isAdmin,
        setToken,
        logout: () => setToken(null)
    }), [token, username, isAdmin]);

    return <AuthContext.Provider value={contextValue}>{children}</AuthContext.Provider>;
};

export const useAuth = () => useContext(AuthContext);