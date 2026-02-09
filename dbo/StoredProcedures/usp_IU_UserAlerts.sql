
CREATE PROCEDURE [usp_IU_UserAlerts] 
/*
Author		: Haresh Kyada
Updated On	: 01/12/2016
Description : Insert or update for user alerts setting for new requirement and candidate create
Parameters	: Exec [usp_IU_UserAlerts] 1,'1,2,3'
*/
(
	@UserID INT=0
	,@StateIDs VARCHAR(max) = NULL	
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @tbl TABLE (RowID INT,StateID INT)

		INSERT INTO @tbl
		SELECT * 
			FROM DelimitedSplit8K(@StateIDs, ',')where Item<>0


		DELETE FROM UserAlerts Where UserID=@UserID and StateID not in (
		SELECT stateID from @tbl)


		DELETE FROM @tbl where StateID in(select StateID from UserAlerts Where UserID=@UserID)
		
		INSERT INTO UserAlerts(UserID,StateID)
			Select @UserID,StateID from @tbl		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
		ROLLBACK TRAN;
	END CATCH;
END

GO

