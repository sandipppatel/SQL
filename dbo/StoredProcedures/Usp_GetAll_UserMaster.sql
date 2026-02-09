CREATE PROCEDURE [Usp_GetAll_UserMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Get All Record of dbo.UserMaster
	--Parameters	: Exec [Usp_GetAll_UserMaster] @SearchString = ''
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'UserEmail'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@RoleID INT = 0
	,@IsActive BIT = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@SearchString is null or @SearchString = '')
		    BEGIN
			 SET @SearchString ='""'
		    END


		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM UserMaster WITH (NOLOCK)
			END
		

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT UM.UserID
			  ,UM.UserEmail
			  ,LM.LocationName as OfficeLocation
			  ,UM.RoleID
			  ,UM.IsActive
			  ,UM.DisplayUserName
			  ,UM.CompanyID
			  ,UM.Extension
			  ,RM.RoleName
			  ,COUNT(0) OVER () AS TotalCount
			  ,UserAPI.Monster
			  ,UserAPI.CareerBuilder
			  ,USA.IsAccess AS SMS
		FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID=UM.RoleID
			INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationID = UM.LocationID
			LEFT JOIN 
			(
			select userID,
			convert(bit,min(case when ApiPortalID = 1 then convert(int,IsAccess) end)) Monster,
			convert(bit,min(case when ApiPortalID = 2 then convert(int,IsAccess) end)) CareerBuilder
			from UserApiAccess 
			group by UserID
			) UserAPI on UserAPI.UserID=um.UserID
			LEFT JOIN UserSMSAccess USA WITH (NOLOCK) ON USA.UserID=um.UserID
			
		WHERE ((@RoleID<>0 and um.RoleID=@RoleID) OR (@RoleID=0 and 1=1))
		AND
		((@IsActive is not null and um.IsActive=@IsActive) OR (@IsActive is null and 1=1))
		AND
			((
				(
					@SearchString <> '""'
					 
					)
				AND  CONTAINS((UserEmail,Extension,DisplayUserName,WorkPhone), @SearchString) 
				)
			OR (
				(	@SearchString = '""'
					)
				AND (1 = 1)
				)
			)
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
				WHEN @OrderBy = 'UserEmail'
					AND @SortBy = 0
					THEN UM.UserEmail
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserEmail'
					AND @SortBy = 1
					THEN UM.UserEmail
				END DESC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 0
					THEN RM.RoleName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 1
					THEN RM.RoleName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN UM.IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN UM.IsActive
				END DESC			
			,CASE 
				WHEN @OrderBy = 'DisplayUserName'
					AND @SortBy = 0
					THEN DisplayUserName
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisplayUserName'
					AND @SortBy = 1
					THEN DisplayUserName
				END DESC
			,CASE 
				WHEN @OrderBy = 'Extension'
					AND @SortBy = 0
					THEN Extension
				END ASC
			,CASE 
				WHEN @OrderBy = 'Extension'
					AND @SortBy = 1
					THEN Extension
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 0
					THEN UM.CompanyID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 1
					THEN UM.CompanyID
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

