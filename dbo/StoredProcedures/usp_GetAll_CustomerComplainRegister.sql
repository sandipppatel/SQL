CREATE PROCEDURE [usp_GetAll_CustomerComplainRegister]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 13-10-2016
	-- Description	: Get All Record of dbo.CustomerComplainRegister
	--Parameters	: Exec [Usp_GetAll_CustomerComplainRegister] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 1000
	,@ClientID int=0
	,@SearchString VARCHAR(100) = '""'
	,@StartDate DATETIME = NULL --N'2017-05-15'
	,@EndDate DATETIME = NULL  --N'2017-05-31'
	,@OrderBy VARCHAR(50) = 'ComplainDate'
	,@SortBy BIT = 1 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM CustomerComplainRegister WITH (NOLOCK)
			END

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @PageSize

		IF (@SearchString = '' or @SearchString IS NULL)
			BEGIN
				SET @SearchString = '""'
			END
		 IF @StartDate IS NULL OR @StartDate = ''
			 BEGIN
				SET @StartDate = CAST('1900-01-01 00:00:00' AS DATETIME)
				SET @EndDate = CAST('9999-12-31 23:59:59' AS DATETIME)
			 END

		-----------
		SELECT		CCR.CustomerComplainRegisterID,
						CM.ClientName, 
						CCR.Complain, 
						CCR.ComplainDate, 
                        CCAD.RootCauseAnalysis, 
						CCAD.CorrectiveAction, 
                        CCAD.DateOfCorrectiveAction, 
						CCAD.PreventativeAction, 
                        CCAD.DateOfPreventativeAction,
						CCAD.CustomerComplainActionDetailID,
						ComplainRecordedBy = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = CCR.CreatedBy),
						CCR.CreatedDate,
						CCSM.CustomerComplainStatusText
						,COUNT(CCR.CustomerComplainRegisterID) OVER () AS TotalCount
		FROM            dbo.ClientMaster CM WITH(NOLOCK)INNER JOIN
                         dbo.CustomerComplainRegister CCR WITH(NOLOCK) ON CM.ClientID = CCR.ClientID INNER JOIN
                         dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK) ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID INNER JOIN
						 dbo.CustomerComplainStatusMaster CCSM WITH(NOLOCK) ON CCAD.CustomerComplainStatusID = CCSM.CustomerComplainStatusID						
			Where  CCR.IsActive = 1 
				AND	(
						(
							@SearchString <>  '""' AND 
							CONTAINS(CM.ClientName,@SearchString)
							OR 
							Contains(CCR.Complain, @SearchString)
							OR
							Contains((CCAD.RootCauseAnalysis,CCAD.CorrectiveAction,CCAD.PreventativeAction),@SearchString)
						)
							OR 
						((@SearchString = '""' or @SearchString IS NULL)  and 1 = 1)
					)
				AND (
					(@ClientID<>0 and CM.ClientID=@ClientID)
					OR
						(@ClientID=0 and 1=1)
					)
				AND	CAST(CCR.ComplainDate AS DATE) between  CAST(@StartDate as DATE)
					    and   CAST(@EndDate AS DATE)
					
		ORDER BY CASE 
				WHEN @OrderBy = 'ComplainDate'
					AND @SortBy = 0
					THEN CCR.ComplainDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'ComplainDate'
					AND @SortBy = 1
					THEN CCR.ComplainDate
				END DESC
			,CASE 
				WHEN @OrderBy = 'Complain'
					AND @SortBy = 0
					THEN CCR.Complain
				END ASC
			,CASE 
				WHEN @OrderBy = 'Complain'
					AND @SortBy = 1
					THEN CCR.Complain
				END DESC

			,CASE 
				WHEN @OrderBy = 'RootCauseAnalysis'
					AND @SortBy = 0
					THEN CCAD.RootCauseAnalysis
				END ASC
			,CASE 
				WHEN @OrderBy = 'RootCauseAnalysis'
					AND @SortBy = 1
					THEN CCAD.RootCauseAnalysis
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 0
					THEN CM.ClientName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 1
					THEN CM.ClientName
				END DESC 
			,CASE 
				WHEN @OrderBy = 'CustomerComplainStatusText'
					AND @SortBy = 0
					THEN CCSM.CustomerComplainStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'CustomerComplainStatusText'
					AND @SortBy = 1
					THEN CCSM.CustomerComplainStatusText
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

