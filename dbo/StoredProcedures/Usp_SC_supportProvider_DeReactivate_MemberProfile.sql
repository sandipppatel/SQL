
CREATE PROCEDURE[Usp_SC_supportProvider_DeReactivate_MemberProfile]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 08-04-2024
-- Description	: Activate or deActivate Support Provider Member Profile
-- Parameters	: Exec [Usp_SC_supportProvider_DeReactivate_MemberProfile] 42,32
-- =============================================
@UserID INT = 0,
@IsActive bit = 0
AS
	BEGIN
		BEGIN TRY
		SET NOCOUNT ON;
			  Update UserMaster
				Set IsActive = @IsActive 
			  Where UserId = @UserID

			  SELECT @@ROWCOUNT;
		END TRY
		BEGIN CATCH
			EXEC dbo.Usperrorhandling;        
		END CATCH;
	END;

GO

