
CREATE PROCEDURE  [Beta_usp_ClientDocumentMap]
/*
	Author		:	Haresh
	Created date:	23/09/2017
	Parameters	:	Exec [Usp_ClientDocumentMap] 1 , 50, NULL
*/
	@CompanyID tinyint=1
	,@ClientID int =0
	,@ContractTypeID int =null
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
				select cd.ClientDocumentOnContractID, dm.DocumentName from ClientDocumentOnContract	cd 
			inner join ClientContractTypeDocument ccd on ccd.ClientContractTypeDocumentID= cd.ClientContractTypeDocumentID
			inner join ContractTypeMaster ctm on ctm.ContractTypeID=ccd.ContractTypeID 
			inner join DocumentMaster dm on dm.DocumentID=cd.DocumentID
			where cd.CompanyID=@CompanyID AND  ClientID=@ClientID
			and ctm.ContractTypeID=@ContractTypeID
	
	
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

