


CREATE PROCEDURE [Usp_IU_UserApiAccess]
-- =============================================
-- Author		: Sandip patel
-- Create date	: 13-09-2016
-- Description	: Insert or update UserApiAccess for individual 
/*
	Parameters	: Exec [Usp_IU_UserApiAccess] 
*/
-- =============================================
	@UserID int = 0
	,@ApiPortalID int = 1
	,@IsAccess bit = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
 
			IF NOT EXISTS(SELECT 1 FROM UserApiAccess WHERE UserID = @UserID AND ApiPortalID=@ApiPortalID)
				BEGIN
					INSERT INTO [dbo].[UserApiAccess]
							([UserID]
							,[ApiPortalID]
							,[IsAccess])
						VALUES
							(@UserID 
							,@ApiPortalID
							,@IsAccess)
				END
			ELSE	
				BEGIN
					UPDATE [dbo].UserApiAccess
					   SET [UserID] = @UserID
						  ,[ApiPortalID] = @ApiPortalID
						  ,[IsAccess] = @IsAccess
					 WHERE  UserID = @UserID AND ApiPortalID=@ApiPortalID
				END 	 
	SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH; 
END

GO

