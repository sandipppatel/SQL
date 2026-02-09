
CREATE PROCEDURE [Usp_SC_Community_Member_U_Email]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 20-11-2022
-- Description	: Update Member email 
-- EXEC Usp_SC_Usp_SC_Community_Member_U_Email 6004,'pm@devlop.com', 'pradeep@devlop.com'
-- =============================================
@CommunityMemberID AS INT = NULL,
@NewEmail AS VARCHAR(255) = NULL,
@CurrentEmail AS VARCHAR(255) = NULL
AS
BEGIN
	BEGIN TRY
		IF NOT EXISTS (SELECT 1 FROM CommunityMemberMaster WITH(NOLOCK) WHERE Email = @NewEmail)
			BEGIN			
			UPDATE CommunityMemberMaster SET Email = @NewEmail WHERE CommunityMemberID = @CommunityMemberID --AND Email = @CurrentEmail;				 

			DECLARE @UserID INT=0
			SELECT @UserID=UserID FROM UserCommunityMappingTxn WITH(NOLOCK) WHERE CommunityMemberID=@CommunityMemberID

			IF(@UserID>0 AND NOT EXISTS(SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail  = @NewEmail))
				BEGIN
					UPDATE UserMaster
					SET UserEmail= @NewEmail 
					WHERE UserID = @UserID;						
					
					IF NOT EXISTS(SELECT 1 FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserEmail = @NewEmail)
						BEGIN
							UPDATE TalentArbor.dbo.UserMaster SET UserEmail=@NewEmail WHERE UserEmail = @CurrentEmail;
						END
		
				INSERT INTO CandidateAppVerification(EmailCode,IsVerify,VerificationDate,EntryDate,CompanyID,VerificationEmail,VerificationType)
				SELECT LEFT(CAST(RAND()*1000000000+999999 AS INT),6),1,GETDATE(),GETDATE(),1,@NewEmail,2

				DECLARE @ClientHiringManagerID INT=0
				SELECT @ClientHiringManagerID=ClientHiringManagerID FROM ClientUserTxn WITH(NOLOCK) WHERE UserID=@UserID
				
				IF(@ClientHiringManagerID>0 AND NOT EXISTS(SELECT 1 FROM ClientHiringManagerMaster WITH(NOLOCK) WHERE Email = @NewEmail))
					BEGIN
						UPDATE ClientHiringManagerMaster
						SET Email= @NewEmail 
						WHERE ClientHiringManagerID = @ClientHiringManagerID;						

						IF NOT EXISTS(SELECT 1 FROM TalentArbor.dbo.ClientHiringManagerMaster WITH(NOLOCK) WHERE Email = @NewEmail)
							BEGIN
								UPDATE TalentArbor.dbo.ClientHiringManagerMaster SET Email=@NewEmail WHERE Email = @CurrentEmail;
							END
					END
				END
				
				SELECT @CommunityMemberID;
			END
		ELSE
			BEGIN
				SELECT 0;
			END		
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;	
END

GO

