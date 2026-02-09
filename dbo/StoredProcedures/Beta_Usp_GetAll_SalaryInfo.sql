CREATE PROCEDURE [Beta_Usp_GetAll_SalaryInfo]
	/*
Author		: Shailesh Desai
Created On	: 16/Jan/2023
Description	: Client Beta_Usp_GetAll_SalaryInfo...............
Parameters	:			
				
EXEC  [dbo].[Beta_Usp_GetAll_SalaryInfo]
				@PageNo  = 3
				,@PageSize  = 2
				,@ClientID=115	
*/
	-- @ClientID int =null,
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Description'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		if(@PageSize=0)
		begin
		 Select @PageSize=count(0) from ClientInteraction
		end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientLocationSalaryTxnID
				--,ClientID
				,CNT.CountryName
				,CLT.ISSalaryVisible
				,CLT.StateID
				,CLT.CityID
				,SM.StateName
				,ISNULL(CM.CityName,'-') AS CityName
				,ISSalaryVisible
				,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = CLT.CreateBy)
				,clt.CreatedDate
				,Count(1)Over() as TotalCount			
		FROM ClientLocationSalaryTxn CLT WITH (NOLOCK)
		
		INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CLT.StateID
		INNER JOIN CountryMaster CNT WITH (NOLOCK) ON CNT.CountryID = SM.CountryID
		LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = CLT.CityID
		WHERE 
		--ClientID=@ClientID 		AND
		((@SearchString <> '' AND @SearchString IS NOT NULL)
				AND SM.StateName LIKE '%' + @SearchString + '%'
				OR ((@SearchString IS NULL OR @SearchString = '')
				AND (1 = 1)
				))
						
		ORDER BY CNT.CountryName ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END


-- SELECT * from ClientLocationSalaryTxn

GO

