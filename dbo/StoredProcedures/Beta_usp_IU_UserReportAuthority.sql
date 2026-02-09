

CREATE PROCEDURE [Beta_usp_IU_UserReportAuthority] 
/*
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	Decription : Insert User record to UserReportAuthority table......
	Parameters : ---
*/
(@UserID INT = 0,
@ParentUserID NVARCHAR(2000) = NULL
,@CompanyID TINYINT=NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    
    DECLARE @tblUserID AS TABLE
        (
          RowID INT,
          TempID INT
        )
	IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=um.CompanyID From UserMaster Um WITH (NOLOCK) WHERE UserID=@UserID
			END
    INSERT INTO @tblUserID
		SELECT *   FROM DelimitedSplit8K(@ParentUserID, ',')

	delete from @tblUserID where TempID=0

    DECLARE @min INT
    DECLARE @max INT
    DECLARE @TempID INT

    SELECT @min = MIN(rowID) FROM @tblUserID
    SELECT @max = MAX(rowID)FROM @tblUserID

    WHILE (@min <= @max)
      BEGIN
        SELECT @TempID = tempID FROM @tblUserID WHERE rowID = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM UserReportAuthority
            WHERE UserID = @UserID
              AND ParentUserID = @TempID
          )
          BEGIN
            INSERT INTO dbo.UserReportAuthority
                (
                  UserID,
                  ParentUserID
				  ,CompanyID
                )
              VALUES
                (
                  @UserID,
                  @TempID
				  ,@CompanyID
                )
          END

        SET @min = @min + 1
      END
   SELECT 0 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

