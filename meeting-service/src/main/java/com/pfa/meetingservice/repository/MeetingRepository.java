package com.pfa.meetingservice.repository;

import com.pfa.meetingservice.model.Meeting;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface MeetingRepository extends JpaRepository<Meeting, Long> {
    Optional<Meeting> findByRoomName(String roomName);
}
