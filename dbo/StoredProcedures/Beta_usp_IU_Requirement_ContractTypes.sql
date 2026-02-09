



CREATE PROCEDURE [Beta_usp_IU_Requirement_ContractTypes] 
/*
	Author		:	Haresh Kyada
	Created date:	10/10/2017
	Description	:	Requirement Contract Type Update ...
 	Parameters	:	EXEC [dbo].[usp_IU_Requirement_ContractTypes]
							@RequirementID  = 115225 ,
							@ContractTypeIDs = 1 
*/
(
@RequirementID INT = 0
,@ContractTypeIDs VARCHAR(MAX) = NULL
,@CompanyID TINYINT=0
)
AS

BEGIN
  BEGIN TRY
		SET NOCOUNT ON
        DECLARE @tblContractType TABLE(rowId INT,contractTypeID INT)
		
		INSERT INTO @tblContractType
			SELECT * FROM DelimitedSplit8K(@ContractTypeIDs, ',')
		DELETE FROM RequirementContractTypeTxn WHERE RequirementID = @RequirementID
			AND ContractTypeID NOT IN(
				SELECT contractTypeID
					FROM @tblContractType)

		INSERT INTO RequirementContractTypeTxn(ContractTypeID,RequirementID,CompanyID)
            SELECT  contractTypeID,@RequirementID,@CompanyID
				FROM @tblContractType
				WHERE contractTypeID NOT IN (SELECT ContractTypeID 
					FROM RequirementContractTypeTxn WHERE RequirementID=@RequirementID)

    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

