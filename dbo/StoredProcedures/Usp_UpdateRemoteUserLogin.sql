


CREATE PROCEDURE [Usp_UpdateRemoteUserLogin]
-- =============================================
-- Author		: Sandip patel
-- Create date	: 12-09-2016
-- Description	: update RemoteUserLogin into UserMaster 
/*
	Parameters	: Exec [Usp_UpdateRemoteUserLogin] 
*/
-- =============================================
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
 
			IF NOT EXISTS
			(
					SELECT 1 FROM RemoteUserLogin RUL WITH(NOLOCK) INNER JOIN  UserMaster UM WITH(NOLOCK) ON UM.UserID = RUL.UserID
						WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(RUL.STARTDATE AS DATE) 
											AND   CAST(RUL.EndDate AS DATE)
						AND UM.IsRemote = 1
			)
				BEGIN
					UPDATE [dbo].[UserMaster]
					   SET IsRemote = 0
					 WHERE  EXISTS (SELECT 1 FROM RemoteUserLogin RUL WITH(NOLOCK) INNER JOIN  UserMaster UM WITH(NOLOCK) ON UM.UserID = RUL.UserID
						WHERE UserMaster.UserID = RUL.UserID
							AND	CAST(GETDATE() AS DATE) >  CAST(RUL.EndDate AS DATE) AND UM.IsRemote = 1)
					AND IsRemote = 1
				END 	 
	 
		SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH; 
END

GO

