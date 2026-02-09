
CREATE PROCEDURE [Beta_usp_GetAll_ClientHiringManagers]
	/*
Author		: HARESH KYADA
Created On	: 09/22/2017
Description	: Client ContactDetails...............
Parameters	: EXEC  [dbo].[Beta_usp_GetAll_ClientHiringManagers] @CompanyID=1,@ClientID=31,
				@PageNo = 1,
				@PageSize = 50,
				@SearchString='""',
				@OrderBy= '',
				@SortBy=0
				
*/
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            01-March-2024			      Kruti tur                     Handled @OrderBy '' - 10096
------------------------------------------------------------------------------------------------------
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ClientHiringManagerName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
	
	IF @OrderBy = ''
	BEGIN 
	SET @OrderBy = 'ClientHiringManagerName'
	END

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) FROM ClientHiringManagerMaster	chm WITH (NOLOCK)
					WHERE CHM.CompanyID=@CompanyID
						AND chm.ClientID=@ClientID	
			END
		
		IF(@PageSize=0)
			SET @PageSize=1

		SELECT	chm.ClientHiringManagerID
				,CHM.ClientHiringManagerName
				,CHM.Title
				,CHM.Email
				,Phone=stuff(stuff(CHM.Phone, 4, 0, '-'), 8, 0, '-')
				,CHM.Extension								
				,AM.FullAddress
				,dm.DepartmentName
				,CHM.IsActive
			    ,COUNT(chm.ClientHiringManagerID) over() AS TotalCount
		 FROM ClientHiringManagerMaster	chm WITH (NOLOCK)
			LEFT JOIN DepartmentMaster dm WITH (NOLOCK) 
				ON dm.DepartmentID=chm.DepartmentID
			LEFT JOIN ClientHiringManagerContactTxn chmCT WITH (NOLOCK) 
				ON chmCT.ClientHiringManagerID =chm.ClientHiringManagerID
			LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) 
				ON AM.AddressID = chmCT.AddressID		
		where CHM.CompanyID=@CompanyID
			AND chm.ClientID=@ClientID	
			AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
            AND ClientHiringManagerName LIKE '%' + @SearchString + '%' ) 
				 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))
		ORDER BY CASE 
				WHEN @OrderBy = 'ClientHiringManagerName'
					AND @SortBy = 0
					THEN ClientHiringManagerName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientHiringManagerName'
					AND @SortBy = 1
					THEN ClientHiringManagerName
				END DESC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 0
					THEN Email
				END ASC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 1
					THEN Email
				END DESC
			,CASE 
				WHEN @OrderBy = 'DepartmentName'
					AND @SortBy = 0
					THEN DepartmentName
				END ASC
			,CASE 
				WHEN @OrderBy = 'DepartmentName'
					AND @SortBy = 1
					THEN DepartmentName
				END DESC
			,CASE 
				WHEN @OrderBy = 'Title'
					AND @SortBy = 0
					THEN Title
				END ASC
			,CASE 
				WHEN @OrderBy = 'Title'
					AND @SortBy = 1
					THEN Title
				END DESC
			,CASE 
				WHEN @OrderBy is null or @OrderBy=''
					THEN Title
				END ASC 
		Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

