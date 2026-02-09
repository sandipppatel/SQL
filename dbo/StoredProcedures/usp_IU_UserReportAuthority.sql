CREATE PROCEDURE [usp_IU_UserReportAuthority] 
/*
	Author: Nehal & Haresh & Nikita
	Created On :29-08-2015
	Decription : Insert User record to UserReportAuthority table......
	Parameters : ---
*/
(@UserID INT = 0,
@ParentUserID NVARCHAR(2000) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    
    DECLARE @tblUserID AS TABLE
        (
          RowID INT,
          TempID INT
        )

    INSERT INTO @tblUserID
    SELECT *
    FROM DelimitedSplit8K(@ParentUserID, ',')

	delete from @tblUserID where TempID=0

    DECLARE @min INT
    DECLARE @max INT
    DECLARE @TempID INT

    SELECT @min = MIN(rowID)
    FROM @tblUserID
    SELECT @max = MAX(rowID)
    FROM @tblUserID

    WHILE (@min <= @max)
      BEGIN
        SELECT @TempID = tempID
        FROM @tblUserID
        WHERE rowID = @min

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
                )
              VALUES
                (
                  @UserID,
                  @TempID
                )
          END

        SET @min = @min + 1
      END
    --DELETE FROM UserReportAuthority
    --WHERE UserID = @UserID
    --  AND ParentUserID NOT IN
    --  (
    --    SELECT TempID
    --    FROM @tblUserID
    --  )
    SELECT 0 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

