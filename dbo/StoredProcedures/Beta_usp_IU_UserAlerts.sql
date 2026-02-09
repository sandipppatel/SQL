
CREATE PROCEDURE [Beta_usp_IU_UserAlerts] 
/*
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
Description : Insert or update for user alerts setting for new requirement and candidate create
Parameters	: Exec [usp_IU_UserAlerts] 1,'1,2,3'
*/
(
	@UserID INT=0
	,@StateIDs VARCHAR(max) = NULL	
	,@CompanyID TINYINT=NULL
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @tbl TABLE (RowID INT,StateID INT)
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=um.CompanyID From UserMaster Um WITH (NOLOCK) WHERE UserID=@UserID
			END
		INSERT INTO @tbl
		SELECT * 
			FROM DelimitedSplit8K(@StateIDs, ',')where Item<>0


		DELETE FROM UserAlerts Where UserID=@UserID and StateID not in (
		SELECT stateID from @tbl)


		DELETE FROM @tbl where StateID in(select StateID from UserAlerts Where UserID=@UserID)
		
		INSERT INTO UserAlerts(UserID,StateID,CompanyID)
			Select @UserID,StateID,@CompanyID from @tbl		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
		ROLLBACK TRAN;
	END CATCH;
END

GO

