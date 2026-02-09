CREATE PROCEDURE [dbo].[Usp_ClientDocumentMap]
/*
	Author		:	Haresh
	Created date:	21/10/2015
	Parameters	:	Exec [Usp_ClientDocumentMap] 1 , 50, NULL
*/
	@ClientID int =0,	
	@ContractTypeID int =null
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
				select cd.ClientDocumentOnContractID, dm.DocumentName from ClientDocumentOnContract	cd 
			inner join ClientContractTypeDocument ccd on ccd.ClientContractTypeDocumentID= cd.ClientContractTypeDocumentID
			inner join ContractTypeMaster ctm on ctm.ContractTypeID=ccd.ContractTypeID 
			inner join DocumentMaster dm on dm.DocumentID=cd.DocumentID
			where ClientID=@ClientID
			and ctm.ContractTypeID=@ContractTypeID
	
	
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

