CREATE PROCEDURE [Beta_usp_GetAll_IncentiveConfigMaster]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 10-09-2019
-- Description	: Get All Record of dbo.BusinessTypeMaster
--Parameters	: 
--Exec [Beta_usp_GetAll_IncentiveConfigMaster]  
--	,@PageNo  = 1
--	,@IncentiveTypeID  = 0
--	,@RoleID  = 0
--	,@Quarters  = 0
--	,@Years  = 0
--	,@PageSize  = 0
--	,@SearchString = NULL
--	,@OrderBy  = 'RoleName'
--	,@SortBy  = 0 

-- ============================================= 
	@PageNo INT = 1
	,@PageSize INT = 0
	,@IncentiveTypeID INT = 0
	,@RoleID INT = 0
	,@Quarters INT = 0
	,@Years INT = 0
	,@SearchString VARCHAR(100) = '""'
	,@OrderBy VARCHAR(50) = 'RoleName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @CompanyID tinyint=1;
		IF(@CompanyID=0 OR @CompanyID is null)
			BEGIN
				SET @CompanyID=1
			END  

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM IncentiveConfigMaster WHERE CompanyID = @CompanyID
		END

		DECLARE @firstRecord INT

		IF(@RoleID=0)
			BEGIN
				SET @RoleID=NULL
			END
		IF(@IncentiveTypeID=0)
			BEGIN
				SET @IncentiveTypeID=NULL
			END
		IF(@Quarters=0)
			BEGIN
				SET @Quarters=NULL
			END

		IF(@Years=0)
			BEGIN
				SET @Years=NULL
			END

		  IF(@SearchString='' OR @SearchString IS NULL)
			BEGIN
				SET @SearchString = '""'
			END
		

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT IncentiveConfigID
				,ICM.RoleID
				,ICM.Years
				,ICM.Quarters
				,ICM.QuarterStartDate
				,ICM.QuarterEndDate
				,ICM.MarginMin
				,ICM.MarginMax
				,ICM.ProposedAmount
				,ICM.IncentiveTypeID
				,ICM.ConditionID
				,ICM.CompanyID
				,RM.RoleName
				,CM.ConditionText
				,QuarterText='Q'+ltrim(rtrim(str(ICM.Quarters)))+'-'+ltrim(rtrim(str(ICM.Years)))
				,IncentiveTypeText=CASE WHEN ICM.ConditionID=1 THEN --1 for below
					 'For Every '+ ITM.IncentiveTypeText +' '+ CM.ConditionText +' $' + convert(varchar,convert(decimal(8,2),ICM.MarginMin)) +' Margin'
				WHEN ICM.ConditionID=2 THEN --2 for Between
					'For Every '+ ITM.IncentiveTypeText +' '+ CM.ConditionText +' $' + convert(varchar,convert(decimal(8,2),ICM.MarginMin)) +' To $' + convert(varchar,convert(decimal(8,2),ICM.MarginMax)) +' Margin'
				 WHEN ICM.ConditionID =3 THEN --3 for greater
					'For Every '+ ITM.IncentiveTypeText +' '+ CM.ConditionText +' Then $' + convert(varchar,convert(decimal(8,2),ICM.MarginMin)) +' Margin'
				END
			,COUNT(0) over() AS TotalCount
		FROM IncentiveConfigMaster ICM WITH(NOLOCK)
			INNER JOIN IncentiveTypeMaster ITM WITH(NOLOCK)
				ON ICM.IncentiveTypeID=ITM.IncentiveTypeID
			INNER JOIN ConditionMaster CM WITH(NOLOCK)
				ON ICM.ConditionID=CM.ConditionID
			INNER JOIN RoleMaster  RM WITH(NOLOCK)
				ON ICM.RoleID=RM.RoleID

		WHERE ICM.CompanyID=@CompanyID 
		AND ICM.RoleID=ISNULL(@RoleID,ICM.RoleID)
		AND ICM.Quarters=ISNULL(@Quarters,ICM.Quarters)
		AND ICM.Years=ISNULL(@Years,ICM.Years)
		AND ICM.IncentiveTypeID=ISNULL(@IncentiveTypeID,ICM.IncentiveTypeID)
		AND(
				(
					@SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND IncentiveTypeText LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = '""'
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 0
					THEN RoleName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 1
					THEN RoleName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveTypeText'
					AND @SortBy = 0
					THEN IncentiveTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveTypeText'
					AND @SortBy = 1
					THEN IncentiveTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

