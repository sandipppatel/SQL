
CREATE PROCEDURE[Usp_SC_IU_CommunityEventInvitation] 

-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 05 JAN 2023
-- Description	: Event invitation action taken by invite member
-- =============================================
@CommunityEventParticipantID AS INT = NULL,
@CommunityMemberID AS INT = NULL,
@CommunityEventID AS INT = NULL,
@EventStatusID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		UPDATE CommunityEventParticipant 
			SET EventStatusID=@EventStatusID
			,ResponseDate=GETDATE()
		WHERE CommunityEventParticipantID=@CommunityEventParticipantID
		AND CommunityEventID=@CommunityEventID
		AND CommunityMemberID=@CommunityMemberID
		select 1
	END TRY
	BEGIN CATCH
		
		EXEC uspErrorHandling;
		select 0
	END CATCH;
	SET NOCOUNT OFF;
END

GO

