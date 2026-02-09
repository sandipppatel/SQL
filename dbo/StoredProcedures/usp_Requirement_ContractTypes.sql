


CREATE PROCEDURE [usp_Requirement_ContractTypes] 
/*
	Author		:	Nehal and Haresh and Nikita
	Created date:	31-Aug-2014
	Description	:	Requirement Contract Type Update ...
 	Parameters	:	EXEC	 [dbo].[usp_Requirement_ContractTypes]
							@RequirementID  = 115225 ,
							@ContractTypeIDs = 1 
*/
(@RequirementID INT = 0,
@ContractTypeIDs VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    --set @ContractTypeIDs=SUBSTRING(@ContractTypeIDs,0,len(@ContractTypeIDs))
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @ContractTypeID INT
    DECLARE @tblContractType TABLE
        (
          rowId INT,
          contractTypeID INT
        )

    INSERT INTO @tblContractType
    SELECT *
    FROM DelimitedSplit8K(@ContractTypeIDs, ',')

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblContractType

    DELETE FROM RequirementContractTypeTxn
    WHERE RequirementID = @RequirementID
      AND ContractTypeID NOT IN
      (
        SELECT contractTypeID
        FROM @tblContractType
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @ContractTypeID = contractTypeID
        FROM @tblContractType
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementContractTypeTxn  WITH(NOLOCK)
            WHERE ContractTypeID = @ContractTypeID
              AND RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementContractTypeTxn
                (
                  RequirementID,
                  ContractTypeID
                )
            SELECT @RequirementID,
                   @ContractTypeID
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

