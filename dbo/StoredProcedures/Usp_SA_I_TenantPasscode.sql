
CREATE PROCEDURE [Usp_SA_I_TenantPasscode]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 11-08-2022
-- Description:	Insert Tenant Passcode Data
-- =============================================
@TenantPasscodeId INT = 0,
@TenantMasterId INT = NULL,
@FirstName varchar(250) = NULL,
@LastName varchar(250) = NULL,
@Email varchar(250) = NULL,
@Passcode varchar(6) = NULL,
@PasscodeDate datetime = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[TenantPasscode]
			      ([TenantMasterId]
			      ,[FirstName]
			      ,[LastName]
			      ,[Email]
			      ,[Passcode]
			      ,[PasscodeDate])
				VALUES
			      (@TenantMasterId
			      ,@FirstName
			      ,@LastName
			      ,@Email
			      ,@Passcode
			      ,@PasscodeDate)
		COMMIT TRANSACTION;
		SET @TenantPasscodeId = IDENT_CURRENT('TenantPasscode');

	SELECT @TenantPasscodeId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

