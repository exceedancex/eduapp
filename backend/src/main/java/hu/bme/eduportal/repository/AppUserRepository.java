package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.AppUser;
import hu.bme.eduportal.entity.Role;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface AppUserRepository extends JpaRepository<AppUser, Long> {

    Optional<AppUser> findByEmailIgnoreCase(String email);

    List<AppUser> findByRoleIn(Collection<Role> roles);

    long countByRole(Role role);
}