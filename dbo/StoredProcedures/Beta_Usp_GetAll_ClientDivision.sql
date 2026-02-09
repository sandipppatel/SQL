

CREATE PROCEDURE [Beta_Usp_GetAll_ClientDivision]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 08-Oct-2018
	-- Description	: Get All Record of dbo.ClientDivision
	--Parameters	: Exec [Beta_Usp_GetAll_ClientDivision] 
	-- =============================================
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DivisionTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF @SearchString='""'
			BEGIN
				SET @SearchString=NULL
			END

		DECLARE @firstRecord INT
		
		SET @firstRecord = (@pageNo - 1) * @pageSize
		
		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) 
				FROM ClientDivision	CD WITH (NOLOCK)
					WHERE CD.CompanyID=@CompanyID 
						AND ClientID = @ClientID 
				
			END
		
		IF(@PageSize=0)
			SET @PageSize=1

		SELECT ClientDivisionID
				,DivisionTypeText
				,ClientID	
				,COUNT(ClientDivisionID) OVER() AS TotalCount			
		FROM ClientDivision CD WITH (NOLOCK)
		WHERE ClientId=@ClientID AND CD.CompanyID=@CompanyID
		AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
                 AND DivisionTypeText LIKE '%' + @SearchString + '%' ) 
				 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))

		ORDER BY CASE 
				WHEN @OrderBy = 'DivisionTypeText'
					AND @SortBy = 0
					THEN DivisionTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'DivisionTypeText'
					AND @SortBy = 1
					THEN DivisionTypeText
				END DESC
		Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
		--OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

