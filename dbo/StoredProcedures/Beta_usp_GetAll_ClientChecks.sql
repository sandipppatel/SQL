

CREATE PROCEDURE [Beta_usp_GetAll_ClientChecks]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 26-09-2017
	-- Description	: Get All Record of dbo.ClientChecks
	--Parameters	: Exec [Usp_GetAll_ClientChecks] 87
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT = 0
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Checks'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientChecks CCs WITH (NOLOCK)
				INNER JOIN CheckMaster CM WITH (NOLOCK)
					ON CM.CheckID=CCs.CheckID
				INNER JOIN ClientMaster CLM WITH (NOLOCK)
					ON CLM.ClientID = CCs.ClientID
			WHERE CCs.CompanyID=@CompanyID AND CCs.ClientID = @ClientID 
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CCs.ClientCheckID
			,CM.CheckID
			,CCs.ClientID
			,CM.Checks
			,Summary
			,BackgroundAgency
			,IsESignAcceptable
			,IMPComplianceNotes
			,CCs.CreatedBy
			,CCs.CreatedDate
			,CCs.ModifiedBy
			,CCs.ModifiedDate
			,toc.TypeOfCheckID
			,toc.TypeOfCheck
			,toc.TOCSummary
			,CLM.ClientName				
		FROM ClientChecks CCs WITH (NOLOCK)
			INNER JOIN CheckMaster CM WITH (NOLOCK)
				ON CM.CheckID=CCs.CheckID
			INNER JOIN ClientMaster CLM WITH (NOLOCK)
				ON CLM.ClientID = CCs.ClientID
			LEFT OUTER JOIN TypesOfChecks toc WITH (NOLOCK) 
				ON toc.ClientCheckID = CCs.ClientCheckID			
		WHERE CCs.CompanyID=@CompanyID AND CCs.ClientID = @ClientID 
			AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Checks LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 0
					THEN CCs.CreatedDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 1
					THEN CCs.CreatedDate
				END DESC
			,CASE 
				WHEN @OrderBy = 'ModifiedDate'
					AND @SortBy = 0
					THEN CCs.ModifiedDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'ModifiedDate'
					AND @SortBy = 1
					THEN CCs.ModifiedDate
				END DESC
			Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

