CREATE PROCEDURE [usp_Requirement_SubClient] 
/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Sub Client...
 	Parameters	:	EXEC	 [dbo].[usp_Requirement_SubClient] 
							@RequirementID  = 115225 ,
							@SubClientIDs =  NULL 
*/
(@RequirementID INT = 0,
@SubClientIDs VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    --SET @SubClientIDs = SUBSTRING(@SubClientIDs, 0, LEN(@SubClientIDs))
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @SubClientID INT
    DECLARE @tblsubclient TABLE
        (
          rowId INT,
          subClientID INT
        )

    INSERT INTO @tblsubclient
    SELECT *
    FROM DelimitedSplit8K(@SubClientIDs, ',')

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblsubclient		
    DELETE FROM RequirementSubClientTxn
    WHERE RequirementID = @RequirementID
      AND SubClientID NOT IN
      (
        SELECT subClientID
        FROM @tblsubclient
      )	  	
    WHILE (@min <= @max)
      BEGIN
        SELECT @SubClientID = subClientID
        FROM @tblsubclient
        WHERE rowId = @min

        IF (@SubClientID <> 0)
          BEGIN

            IF NOT EXISTS
              (
                SELECT *
                FROM RequirementSubClientTxn WITH(NOLOCK)
                WHERE SubClientID = @SubClientID
                  AND RequirementID = @RequirementID
              )
              BEGIN			  	
                INSERT INTO RequirementSubClientTxn(SubClientID,RequirementID)
                SELECT @SubClientID,
                       @RequirementID
              END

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

