

CREATE PROCEDURE [Beta_usp_GetAll_ClientCustomerComplainRegister]
-- =============================================
	--Author		: HARESH KYADA
	--Created On	: 09/22/2017
	-- Description	: Get Single Record of dbo.CustomerComplainRegister
	-- Parameters	: Exec [usp_GetAll_ClientCustomerComplainRegister] @ClientID=1
-- =============================================
 -- Parameters for CustomerComplainRegister Table
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ComplainDate'
	,@SortBy BIT = 1 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) FROM dbo.ClientMaster CM WITH(NOLOCK)
					INNER JOIN dbo.CustomerComplainRegister CCR WITH(NOLOCK) 
						ON CM.ClientID = CCR.ClientID 
					INNER JOIN dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK) 
						ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID
				WHERE CCR.IsActive = 1 
					AND CM.CompanyID=@CompanyID
					AND CM.ClientID=@ClientID
			END
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 

  		SELECT		CCR.CustomerComplainRegisterID,
						CM.ClientName, 
						CCR.Complain, 
						CCR.ComplainDate, 
                        CCAD.RootCauseAnalysis, 
						CCAD.CorrectiveAction, 
                        CCAD.DateOfCorrectiveAction, 
						CCAD.PreventativeAction, 
                        CCAD.DateOfPreventativeAction,
						CCAD.CustomerComplainActionDetailID
						,CCR.ClientGeneralDocumentID
						,COUNT(CCR.CustomerComplainRegisterID) over() AS TotalCount
		FROM            dbo.ClientMaster CM WITH(NOLOCK)INNER JOIN
                         dbo.CustomerComplainRegister CCR WITH(NOLOCK) ON CM.ClientID = CCR.ClientID INNER JOIN
                         dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK) ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID
			Where CCR.IsActive = 1 AND CM.CompanyID=@CompanyID
			AND CM.ClientID=@ClientID
			AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
            AND (Complain LIKE '%' + @SearchString + '%' 
					OR  PreventativeAction LIKE '%' + @SearchString + '%' )) 
				 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))

		ORDER BY 
			CASE WHEN @OrderBy = 'Complain' AND @SortBy=0 THEN CCR.Complain  
				END ASC,
			CASE WHEN @OrderBy = 'Complain' AND @SortBy=1 THEN CCR.Complain 
				END DESC,
			CASE WHEN @OrderBy = 'ComplainDate' AND @SortBy=0 THEN CCR.ComplainDate  
				END ASC,
			CASE WHEN @OrderBy = 'ComplainDate' AND @SortBy=1 THEN CCR.ComplainDate 
				END DESC,
			CASE WHEN @OrderBy = 'PreventativeAction' AND @SortBy=0 THEN CCAD.PreventativeAction  
				END ASC,
			CASE WHEN @OrderBy = 'PreventativeAction' AND @SortBy=1 THEN CCAD.PreventativeAction 
				END DESC,
			CASE WHEN @OrderBy = 'DateOfPreventativeAction' AND @SortBy=0 THEN CCAD.DateOfPreventativeAction  
				END ASC,
			CASE WHEN @OrderBy = 'DateOfPreventativeAction' AND @SortBy=1 THEN CCAD.DateOfPreventativeAction 
				END DESC
		OFFSET @firstRecord ROWS
			FETCH NEXT @pageSize ROWS only 
				OPTION (RECOMPILE);
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

