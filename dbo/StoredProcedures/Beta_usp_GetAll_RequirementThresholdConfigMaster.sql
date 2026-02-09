

CREATE PROCEDURE [dbo].[Beta_usp_GetAll_RequirementThresholdConfigMaster]
	-- =============================================
	-- Author		: Drashti Patel
	-- Create date	: 11/21/2025
	-- Description	: Get All Record of dbo.RequirementThresholdConfigMaster
	--Parameters	: Exec [Usp_GetAll_RequirementThresholdConfigMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'CountryName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM RequirementThresholdConfigMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RTC.RequirementThresholdConfigMasterID
			,RTC.CountryID
			,RTC.ThresholdValue
			,RTC.EffectiveDate
			,RTC.IsActive
			,RTC.CompanyID
			,Con.CountryName
			,CM.CurrencySymbol
			,CM.Name AS [CurrencyName]
			,COUNT(0) OVER () AS TotalCount
			,(Select TOP(1) ModifiedDate From RequirementThresholdConfigLog  WITH (NOLOCK)
					Where RequirementThresholdConfigMasterID = RTC.RequirementThresholdConfigMasterID
					ORDER BY ModifiedDate DESC) ModifiedDate,
			(Select TOP(1) UM.DisplayUserName From RequirementThresholdConfigLog x WITH (NOLOCK)
				INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = ModifiedBy
			  Where RequirementThresholdConfigMasterID = RTC.RequirementThresholdConfigMasterID
			  ORDER BY x.ModifiedDate DESC)
			AS ModifiedByName,
			(Select TOP(1) ModifiedBy From RequirementThresholdConfigLog  WITH (NOLOCK)
			  Where RequirementThresholdConfigMasterID = RTC.RequirementThresholdConfigMasterID
			  ORDER BY ModifiedDate DESC)
			AS ModifiedBy
		FROM [dbo].[RequirementThresholdConfigMaster] RTC WITH (NOLOCK)
			INNER JOIN CountryMaster Con WITH (NOLOCK) ON Con.CountryID = RTC.CountryID
			INNER JOIN CurrencyMaster CM WITH (NOLOCK) ON CM.CountryID = RTC.CountryID
		WHERE RTC.CompanyID=@CompanyID and RTC.IsActive = 1
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Con.CountryName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY Con.CountryName  ASC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

