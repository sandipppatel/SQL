CREATE PROCEDURE [Beta_usp_GetAll_Client_ByMSP]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 11-Oct-2018
-- Description	: Get All Client List BY  MSP Master 

--EXEC Beta_usp_GetAll_Client_ByMSP 1,1,0,NULL,'ClientName',0,7
-- =============================================
 
	@CompanyID tinyint=1
	--,@PageNo INT = 1
	--,@PageSize INT = 0
	--,@SearchString VARCHAR(100) = NULL
	--,@OrderBy VARCHAR(50) = 'ClientName'
	--,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@MSPMasterID INT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	--IF (@PageSize = 0)
	--	BEGIN
	--		SELECT @PageSize = Count(0)
	--		FROM ClientMaster
	--	END

		--DECLARE @firstRecord INT

		--SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientID,ClientName ,MSPMasterID,COUNT(0) over() AS TotalCount
		FROM ClientMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((@MSPMasterID <> 0 AND @MSPMasterID is not null) AND MSPMasterID=@MSPMasterID
                           OR (@MSPMasterID = 0 OR @MSPMasterID IS NULL AND  1 = 1))
		--AND MSPMasterID=@MSPMasterID
		AND IsActive=1
		ORDER BY ClientName ASC
		--AND ((
		--		(
		--			@SearchString <> ''
		--			AND @SearchString IS NOT NULL
		--			)
		--		AND ClientName LIKE '%' + @SearchString + '%'
		--		)
		--	OR (
		--		(
		--			@SearchString IS NULL
		--			OR @SearchString = ''
		--			)
		--		AND (1 = 1)
		--		))
			--	ORDER BY CASE 
			--	WHEN @OrderBy = 'ClientName'
			--		AND @SortBy = 0
			--		THEN ClientName
			--	END ASC
			--,CASE 
			--	WHEN @OrderBy = 'ClientName'
			--		AND @SortBy = 1
			--		THEN ClientName
			--	END DESC 
				
				--Offset @firstRecord rows

		--FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

