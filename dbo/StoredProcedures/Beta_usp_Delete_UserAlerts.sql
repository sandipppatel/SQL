
CREATE PROCEDURE [Beta_usp_Delete_UserAlerts] 
/*
--	Author :HARESH KYADA 
--	Create date	: 03/13/2018
	Description : Delete for user alerts setting for new requirement and candidate create
	Parameters	: Exec [usp_Delete_UserAlerts] 1,'1,2,3'
*/
(
	@UserID INT=0
	,@StateID INT = 0
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DELETE FROM UserAlerts Where UserID=@UserID and StateID =@StateID
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
		ROLLBACK TRAN;
	END CATCH;
END

GO

