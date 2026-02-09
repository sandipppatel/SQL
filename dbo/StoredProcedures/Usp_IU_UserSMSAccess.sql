



CREATE PROCEDURE [Usp_IU_UserSMSAccess]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 13-02-2018
-- Description	: Insert or update UserSMSAccess for individual 
/*
	Parameters	: Exec [Usp_IU_UserSMSAccess] 
*/
-- =============================================
	@UserID int = 0	
	,@IsAccess bit = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
 
			IF NOT EXISTS(SELECT 1 FROM UserSMSAccess WHERE UserID = @UserID)
				BEGIN
					INSERT INTO [dbo].[UserSMSAccess]
							([UserID]							
							,[IsAccess])
						VALUES
							(@UserID							
							,@IsAccess)
				END
			ELSE	
				BEGIN
					UPDATE [dbo].UserSMSAccess
					   SET [UserID] = @UserID						  
						  ,[IsAccess] = @IsAccess
					 WHERE  UserID = @UserID
				END 	 
	SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH; 
END

GO

