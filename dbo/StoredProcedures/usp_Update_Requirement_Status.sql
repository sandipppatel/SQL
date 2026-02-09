



CREATE PROCEDURE [usp_Update_Requirement_Status] 
/*
Author		:	HARESH KYADA.
Description :	Updtae requirement Status 
Parameter	:	exec [usp_Update_Requirement_Status]  @StatusID = 0,
				@RequirementIDs = NULL 
				
*/
(
	@StatusID INT = 0,
	@RequirementIDs VARCHAR(MAX) = NULL
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @RID INT
    DECLARE @tblReqID TABLE
        (
          rowId INT,
          RID INT
        )

    INSERT INTO @tblReqID 
    SELECT *
    FROM DelimitedSplit8K(@RequirementIDs, ',')


    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblReqID

    WHILE (@min <= @max)
      BEGIN
        SELECT @RID  = RID 
        FROM @tblReqID
        WHERE rowId = @min

        IF EXISTS(
            SELECT count(0)
            FROM RequirementStatusTxn With(Nolock)
            WHERE RequirementID = @RID              
          )
			BEGIN		  
				UPDATE RequirementStatusTxn
					SET StatusID=@StatusID WHERE RequirementID=@RID
			END
		SET @min = @min + 1
      END

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

