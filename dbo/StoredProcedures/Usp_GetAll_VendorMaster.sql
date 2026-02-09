CREATE PROCEDURE [Usp_GetAll_VendorMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 18-Jan-16
	-- Description	: Get All Record of dbo.VendorMaster
	--Parameters	: Exec [Usp_GetAll_VendorMaster] 
	-- =============================================
    @PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = null
	,@OrderBy VARCHAR(50) = ''
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@IsActive BIT=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM VendorMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

	   IF OBJECT_ID('tempdb..#VendorList')IS NOT NULL
	   BEGIN
		  DROP TABLE #VendorList
	   END
	   
	   CREATE TABLE #VendorList (SrNo INT IDENTITY(1,1), VendorID INT NOT NULL )

	   INSERT INTO #VendorList(VendorID)
	   Select VendorID--, VendorName, LEFT(VendorName,1) 
			 from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 1 and LEFT(VendorName,1) Between 'a' and 'z'
		ORDER BY IsActive ASC,LEFT(VendorName,1) ASC
		
	   INSERT INTO #VendorList(VendorID)
		Select  VendorID--, VendorName, LEFT(VendorName,1) 
			 from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 1 and  LEFT(VendorName,1) in ('1','2','3','4','5','6','7','8','9','0', '"')
		 ORDER BY IsActive ASC,LEFT(VendorName,1) ASC
		

	   INSERT INTO #VendorList(VendorID)
	   Select VendorID--, VendorName, LEFT(VendorName,1)   
			 from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 0 and LEFT(VendorName,1) Between 'a' and 'z'
		ORDER BY IsActive ASC,LEFT(VendorName,1) ASC
		
	   INSERT INTO #VendorList(VendorID)
		Select  VendorID--, VendorName, LEFT(VendorName,1)  
			 from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 0 and  LEFT(VendorName,1) in ('1','2','3','4','5','6','7','8','9','0', '"')
		 ORDER BY IsActive ASC,LEFT(VendorName,1) ASC	

 
		SELECT vm.VendorID
			,VendorName
			,OrganizationName
			,Email
			,IsSubContractor
			,IsActive
			,ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END
			,VendorTypeID
			,CompanyID
			,IsBlackListed
			,Mobile=stuff(stuff(Mobile, 4, 0, '-'), 8, 0, '-')
			,Office=stuff(stuff(Office, 4, 0, '-'), 8, 0, '-')
			,Fax=stuff(stuff(Fax, 4, 0, '-'), 8, 0, '-')
			,IsSubscribed
			,CreatedBy
			,CreatedDate=CONVERT(VARCHAR(20),CreatedDate,101)
			,ModifiedBy
			,ModifiedDate=CONVERT(VARCHAR(20),ModifiedDate,101)
			,COUNT(0) OVER () AS TotalCount
			,MX = (Select Count(1) from VendorAsSubContractor vs Where vs.VendorID = VM.VendorID and vm.IsSubContractor = 1 ) 
		FROM VendorMaster VM WITH (NOLOCK)
		 INNER JOIN #VendorList T ON t.VendorID = VM.VendorID
		WHERE  ( (@IsActive is not null and IsActive=@IsActive) or (@IsActive is null and 1=1)  ) and 
		(
			(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND OrganizationName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
	 
		ORDER BY 
			 CASE 
				WHEN @OrderBy  = 'IsActive' and @SortBy = 0
				    THEN IsActive
				END ASC 
			 ,CASE 
				WHEN @OrderBy  = 'IsActive' and @SortBy = 1
				    THEN IsActive
				END DESC
			,CASE 
				WHEN  @OrderBy = 'Email'  
					AND @SortBy = 0
					THEN Email
				END ASC
			 ,CASE 
				WHEN  @OrderBy = 'Email'  
					AND @SortBy = 1
					THEN Email
				END DESC
			,CASE 
				WHEN @OrderBy = 'VendorName'
					AND @SortBy = 0
					THEN VendorName
				END ASC
			,CASE 
				WHEN @OrderBy = 'VendorName'
					AND @SortBy = 1
					THEN VendorName
				END DESC
			,CASE 
				WHEN @OrderBy = 'OrganizationName'
					AND @SortBy = 0
					THEN OrganizationName
				END ASC
			,CASE 
				WHEN @OrderBy = 'OrganizationName'
					AND @SortBy = 1
					THEN OrganizationName
				END DESC
			,CASE 
				WHEN @OrderBy = '' or @OrderBy is null
					AND @SortBy = 0
					THEN t.SrNo
				END ASC
			 ,CASE 
				WHEN @OrderBy = '' or @OrderBy is null
					AND @SortBy = 1
					THEN t.SrNo
				END DESC

			OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

