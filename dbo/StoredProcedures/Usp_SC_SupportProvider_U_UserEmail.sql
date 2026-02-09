
CREATE PROCEDURE[Usp_SC_SupportProvider_U_UserEmail]
-- =============================================
-- Author:		Aravindhan
-- Create date: 13-Jul-2023
-- Description:	Update  email 
-- EXEC Usp_SC_SupportProvider_U_UserEmail 12140,'s-1@ujs.com', 's-1@js.com'
-- =============================================
/*Change History
	Sr,No         Name               Date              CAB ID/Reason                       Changes 
	1			Aravindhan			07-Sep-2023			Missing Script						Made entry in CandidateAppVerification
-- =============================================
*/
@UserID AS INT = NULL,
@NewEmail AS VARCHAR(255) = NULL,
@CurrentEmail AS VARCHAR(255) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	Declare @CompanyID INT = 0;
	SET @CompanyID = (SELECT CompanyID FROM UserMaster  WITH(NOLOCK) WHERE UserID =  @UserID)
		BEGIN TRANSACTION; 
			IF NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @NewEmail)
			BEGIN	
			INSERT INTO CandidateAppVerification(EmailCode,IsVerify,VerificationDate,EntryDate,CompanyID,VerificationEmail,VerificationType)
				SELECT LEFT(CAST(RAND()*1000000000+999999 AS INT),6),1,GETDATE(),GETDATE(),@CompanyID,@NewEmail,2		
				
				UPDATE UserMaster SET UserEmail = @NewEmail WHERE UserID = @UserID AND UserEmail = @CurrentEmail;				 
			END;
		COMMIT TRANSACTION;
	SELECT @UserID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

