package com.vodafone.gno.config;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.vodafone.kramax.bpm.engine.ProcessEngine;
import org.vodafone.kramax.bpm.engine.rest.security.auth.AuthenticationResult;
import org.vodafone.kramax.bpm.engine.rest.security.auth.impl.HttpBasicAuthenticationProvider;
import org.vodafone.kramax.bpm.webapp.impl.security.auth.Authentication;
import org.vodafone.kramax.bpm.webapp.impl.security.auth.AuthenticationUtil;
import org.vodafone.kramax.bpm.webapp.impl.security.auth.Authentications;
import org.vodafone.kramax.bpm.webapp.impl.security.auth.UserAuthentication;

/**
 * Authenticates /engine-rest calls with the webapp login session (used by the Kramax UI),
 * falling back to HTTP Basic for API clients (curl, Postman, external task workers).
 *
 * No WWW-Authenticate challenge is sent, so the browser never shows its native login popup.
 */
public class SessionOrBasicAuthenticationProvider extends HttpBasicAuthenticationProvider {

    @Override
    public AuthenticationResult extractAuthenticatedUser(HttpServletRequest request, ProcessEngine engine) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            Authentications authentications = AuthenticationUtil.getAuthsFromSession(session);
            Authentication authentication = authentications.getAuthenticationForProcessEngine(engine.getName());
            if (authentication instanceof UserAuthentication user) {
                AuthenticationResult result = AuthenticationResult.successful(user.getIdentityId());
                result.setGroups(user.getGroupIds());
                result.setTenants(user.getTenantIds());
                return result;
            }
        }
        return super.extractAuthenticatedUser(request, engine);
    }

    @Override
    public void augmentResponseByAuthenticationChallenge(HttpServletResponse response, ProcessEngine engine) {
        // intentionally empty: a Basic challenge makes the browser show a second login popup
    }
}
