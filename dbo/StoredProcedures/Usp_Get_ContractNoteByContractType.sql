-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get Usp_Get_ContractNoteByContractType
-- Parameters	:	Exec [Usp_Get_ContractNoteByContractType]  1
-- =============================================
CREATE PROCEDURE [Usp_Get_ContractNoteByContractType]
	@ContractTypeID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	select  ContractNote from ContractTypeMaster ctm WITH(NOLOCK)
		inner join ContractMaster cm WITH(NOLOCK)
		on cm.ContractTypeID=ctm.ContractTypeID
		where ctm.ContractTypeID=@ContractTypeID
			and cm.IsActive=1

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

