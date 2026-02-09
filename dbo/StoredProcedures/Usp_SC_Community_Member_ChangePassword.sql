
CREATE PROCEDURE [Usp_SC_Community_Member_ChangePassword]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 DEC 2022
-- Description	: Update the change password for community member
-- EXEC Usp_SC_Community_Member_ChangePassword 12140, 'Lw07wixrMQqbQ1ey5+9JbA==', 'Lw07wixrMQqbQ1ey5+9JbA=='
-- =============================================
@CommunityMemberID AS INT = NULL,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL
AS
BEGIN
	BEGIN TRY 
		SET NOCOUNT ON;
		
		IF EXISTS(SELECT TOP 1 CommunityMemberID FROM CommunityMemberMaster WITH(NOLOCK) WHERE CommunityMemberID = @CommunityMemberID)		
			BEGIN
				UPDATE CommunityMemberMaster
					SET PasswordHashEncoded = @PasswordHashEncoded
						,Salt = @Salt
				WHERE CommunityMemberID = @CommunityMemberID;
				
				DECLARE @UserID INT=0
				SELECT @UserID=UserID FROM UserCommunityMappingTxn WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID

				IF(@UserID>0)
					BEGIN
						UPDATE UserMaster
						SET PasswordHashEncoded = @PasswordHashEncoded
							,Salt = @Salt	
						WHERE UserID = @UserID;						
					

					DECLARE @ClientHiringManagerID INT=0
					SELECT @ClientHiringManagerID=ClientHiringManagerID FROM ClientUserTxn WITH(NOLOCK) WHERE UserID=@UserID
					--IF(@ClientHiringManagerID>0)
					--	BEGIN
					--		UPDATE ClientHiringManagerMaster
					--		SET PasswordHashEncoded = @PasswordHashEncoded
					--			,Salt = @Salt
					--		WHERE ClientHiringManagerID = @ClientHiringManagerID;						
					--	END
					END
				SELECT @CommunityMemberID
			END
		ELSE
			BEGIN
				SELECT 0;
			END
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		SELECT -1;	   
	    EXEC uspErrorHandling;
	END CATCH;
	
END

GO

