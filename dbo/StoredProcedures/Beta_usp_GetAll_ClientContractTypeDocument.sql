

CREATE PROCEDURE [Beta_usp_GetAll_ClientContractTypeDocument]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09/29/2017
	-- Description	: Get All Record of dbo.ClientContractTypeDocument
	--Parameters	: Exec [usp_GetAll_ClientContractTypeDocument] 
	-- =============================================
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	--,@PageNo INT = 1
	--,@PageSize INT = 10
	--,@SearchString VARCHAR(100) = NULL
	--,@OrderBy VARCHAR(50) = 'ContractTypeText'
	--,@SortBy BIT = 0 --Asc=0 ,desc=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @firstRecord INT
		
		--SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CTM.ContractTypeID,CTM.ContractTypeText,  DM.DocumentID,DM.DocumentName,
		CDOC.ClientContractTypeDocumentID,CDOC.IsOptional,CDOC.IsClearance
		,CDOC.ClientDocumentOnContractID
		 ,COUNT(CCTD.ClientContractTypeDocumentID) over() AS TotalCount											
		FROM ClientContractTypeDocument CCTD WITH (NOLOCK)
			INNER JOIN ContractTypeMaster CTM WITH (NOLOCK) 
				ON CTM.ContractTypeID=CCTD .ContractTypeID
			INNER JOIN ClientDocumentOnContract CDOC WITH(NOLOCK) 
				ON CDOC.ClientContractTypeDocumentID=CCTD.ClientContractTypeDocumentID
			inner join DocumentMaster DM WITH (NOLOCK)
				on dm.DocumentID=CDOC.DocumentID
		WHERE CCTD.CompanyID=@CompanyID AND ClientID=@ClientID
			ORDER BY CCTD.ContractTypeID ASC
		--AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
  --          AND DM.DocumentName LIKE '%' + @SearchString + '%' OR CTM.ContractTypeText like '%'+@SearchString+'%' ) 
		--		 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))
		--ORDER BY CASE 
		--		WHEN @OrderBy = 'DocumentName'
		--			AND @SortBy = 0
		--			THEN DocumentName
		--		END ASC
		--	,CASE 
		--		WHEN @OrderBy = 'DocumentName'
		--			AND @SortBy = 1
		--			THEN DocumentName
		--		END DESC
		--	,CASE 
		--		WHEN @OrderBy = 'ContractTypeText'
		--			AND @SortBy = 0
		--			THEN ContractTypeText
		--		END ASC
		--	,CASE 
		--		WHEN @OrderBy = 'ContractTypeText'
		--			AND @SortBy = 1
		--			THEN ContractTypeText
		--		END DESC			
		--Offset @firstRecord rows
		--FETCH NEXT @pageSize rows ONLY;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

