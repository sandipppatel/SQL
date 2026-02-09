


CREATE PROCEDURE [Usp_IU_RemoteUserLogin]
-- =============================================
-- Author		: Sandip patel
-- Create date	: 12-09-2016
-- Description	: Insert or update RemoteUserLogin for individual 
/*
	Parameters	: Exec [Usp_IU_RemoteUserLogin] 
*/
-- =============================================
	@RemoteUserLoginID INT = 0 
	,@UserID int
	,@StartDate datetime
	,@EndDate datetime
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
 
			IF EXISTS(SELECT 1 FROM RemoteUserLogin WHERE UserID = @UserID AND CAST(STARTDATE AS DATE) = CAST(@StartDate AS DATE))
				BEGIN
					INSERT INTO [dbo].[RemoteUserLogin]
							([UserID]
							,[StartDate]
							,[EndDate])
						VALUES
							(@UserID 
							,@StartDate
							,@EndDate)

					SET @ID = IDENT_CURRENT('RemoteUserLogin')

				END
			ELSE	
				BEGIN
					UPDATE [dbo].[RemoteUserLogin]
					   SET [UserID] = @UserID
						  ,[StartDate] = @StartDate
						  ,[EndDate] = @EndDate
					 WHERE  UserID = @UserID AND CAST(STARTDATE AS DATE) = CAST(@StartDate AS DATE)
					 
					 SELECT  @ID = RemoteUserLoginID FROM RemoteUserLogin WHERE  UserID = @UserID AND CAST(STARTDATE AS DATE) = CAST(@StartDate AS DATE)
				END 	 
	 

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH; 
END

GO

