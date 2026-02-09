

-- =============================================
-- Author:		Haresh Kyada
-- Create date: 19-04-2017
-- Description: Get Usp_Get_ContractNoteByContractType
-- Parameters	:	Exec [Usp_GetAll_ContractNoteByContractType]  1
-- =============================================
CREATE PROCEDURE [Usp_GetAll_ContractNoteByContractType]
	@ContractTypeID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	select  ContractID,ContractName from ContractMaster ctm WITH(NOLOCK)
		inner join ContractTypeMaster cm WITH(NOLOCK)
		on cm.ContractTypeID=ctm.ContractTypeID
		where ctm.ContractTypeID=@ContractTypeID
			and ctm.IsActive=1

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

