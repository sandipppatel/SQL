


CREATE PROCEDURE [Beta_usp_GetAll_UserByRequirement]
/*
Author		: SwetaRana
Updated NO  : 15-11-2019
Description : Retrive the User based on requirement
EXEC [Beta_usp_GetAll_UserByRequirement] 1,50,NULL,46054,'DisplayUserName',0,1

*/
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@RequirementID INT = 1 
	,@OrderBy VARCHAR(50) = 'DisplayUserName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID TINYINT=1

AS
BEGIN
	BEGIN TRY

	IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM UserMaster WITH (NOLOCK)
			END
		IF (@RequirementID IS NULL OR @RequirementID = 0)
			BEGIN
				SET @RequirementID = 1
			END 
		IF (@SearchString IS NULL OR @SearchString = '')
			BEGIN
				SET @SearchString = '""'
			END 

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		;WITH CTE AS (Select TeamLead as UserID 
		FROM RequirementUserTxn RUT WITH(NOLOCK)
		WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID AND TeamLead IS NOT NULL

		UNION 

		SELECT  UserID as UserID From RequirementAssignTxn RAT WITH(NOLOCK) 
		where RequirementID=@RequirementID AND CompanyID=@CompanyID AND UserID IS NOT NULL
			

		UNION 

		Select  AccountManager as UserID FROM RequirementUserTxn RUT WITH(NOLOCK)
		WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID AND AccountManager IS NOT NULL)

		SELECT  C.UserID as UserID,UM.DisplayUserName as DisplayUserName ,RoleID  as RoleID
		,COUNT(0) OVER () AS TotalCount
		FROM CTE C LEFT JOIN UserMaster UM ON C.UserID=UM.UserID  
		WHERE (C.UserID) > 0 AND
		(( @SearchString != '""' AND CONTAINS((DisplayUserName),@SearchString)
					)OR( @SearchString = '""' and 1 = 1))
		ORDER BY CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 0
					THEN UM.UserID
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 1
					THEN UM.UserID
				END DESC
			,CASE 
				WHEN @OrderBy = 'DisplayUserName'
					AND @SortBy = 0
					THEN UM.DisplayUserName
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisplayUserName'
					AND @SortBy = 1
					THEN UM.DisplayUserName
				END DESC
			,CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 0
					THEN UM.RoleID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 1
					THEN UM.RoleID
				END DESC

			 Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);	

	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

