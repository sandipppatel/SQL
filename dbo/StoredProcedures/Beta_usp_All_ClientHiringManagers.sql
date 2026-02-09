


CREATE PROCEDURE [Beta_usp_All_ClientHiringManagers]
	/*
Author		: HARESH KYADA
Created On	: 09/22/2017
Description	: Client ContactDetails...............
Parameters	: EXEC  [dbo].[Beta_usp_All_ClientHiringManagers] @CompanyID=1,@ClientID=1,
				@PageNo = 1,
				@PageSize = 50,
				@SearchString='""',
				@OrderBy= 'ClientContactName',
				@SortBy=0
				
*/
	@CompanyID TINYINT=NULL
	,@ClientID INT =null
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


		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize
		IF @ClientID=0
			BEGIN
				SET @ClientID=NULL
			END
		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) FROM ClientHiringManagerMaster	chm WITH (NOLOCK)
					WHERE CHM.CompanyID=@CompanyID AND ClientID = ISNULL(@ClientID,clientID)					
			END
		
		
			
		IF @SearchString ='' OR @SearchString='""'
			BEGIN
				SET @SearchString=NULL
			END
		

	    ;WITH CRoleName as (
		  SELECT DISTINCT CH1.ClientID,RM.RoleID, Am.DisplayUserName
				    FROM ClientMaster CM1 WITH(NOLOCK)
					    LEFT JOIN ClientHoldingTxn CH1 WITH(NOLOCK)
						    ON CM1.ClientID=CH1.ClientID AND ch1.IsActive=1
					    LEFT JOIN UserMaster AM WITH(NOLOCK)
						    ON CH1.UserID=AM.UserID
					    LEFT JOIN RoleMaster RM WITH(NOLOCK)
						    ON RM.RoleID=CH1.RoleID
						    Where RM.RoleID in (30,11,12,2,33,34,24)
		  )
		  SELECT	chm.ClientHiringManagerID
				,CHM.ClientHiringManagerName
				,CHM.Title
				,CHM.Email
				,Phone=stuff(stuff(CHM.Phone, 4, 0, '-'), 8, 0, '-')
				,CHM.Extension								
				,AM.FullAddress
				,dm.DepartmentName
				,CHM.IsActive
				,CM.ClientName
				,CM.ClientID
				,AccountManager = (
				STUFF((select ','+ DisplayUserName
				    FROM CRoleName 
						    Where RoleID in (2,33,34)
						    AND ClientID = CM.ClientID for XML PATH('')),1,1,'')
				)
			,BusinessDevelopmentManager = (
				STUFF((select ','+ DisplayUserName
				    FROM CRoleName
						    Where RoleID = 24
						    AND ClientID = CM.ClientID FOR XML PATH('')),1,1,'')
				)
			,ServiceDeliveryManagr = (
				STUFF((select ','+ DisplayUserName
				    FROM CRoleName
						    Where RoleID in (30,11,12)
						    AND ClientID = CM.ClientID FOR XML PATH('')),1,1,'')
				)
				,MPS.MSPName
			    ,COUNT(chm.ClientHiringManagerID) over() AS TotalCount
		 FROM ClientHiringManagerMaster	chm WITH (NOLOCK)
			INNER JOIN ClientMaster CM WITH (NOLOCK)
				ON CM.ClientID=chm.ClientID
			LEFT JOIN MSPMaster MPS WITH (NOLOCK)
				ON MPS.MSPMasterID=CM.MSPMasterID
			LEFT JOIN DepartmentMaster dm WITH (NOLOCK) 
				ON dm.DepartmentID=chm.DepartmentID
			LEFT JOIN ClientHiringManagerContactTxn chmCT WITH (NOLOCK) 
				ON chmCT.ClientHiringManagerID =chm.ClientHiringManagerID
			LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) 
				ON AM.AddressID = chmCT.AddressID		
		where CHM.CompanyID=@CompanyID
			AND chm.ClientID=ISNULL(@ClientID,CM.ClientID)
			AND	((@SearchString IS NOT NULL AND ClientHiringManagerName LIKE '%' + @SearchString + '%' ) 
				 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))
			AND CM.IsActive=1 AND chm.IsActive=1
		ORDER BY CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 0
					THEN  CM.ClientName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 1
					THEN CM.ClientName
				END DESC
			,CASE 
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
					THEN chm.Email
				END ASC
			,CASE 
				WHEN @OrderBy = 'Email'
					AND @SortBy = 1
					THEN chm.Email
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

