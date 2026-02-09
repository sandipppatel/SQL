



CREATE PROCEDURE [Beta_usp_GetAll_ClientPartner]
	/*
Author		: HARESH KYADA
Created On	: 09/22/2017
Description	: Client ContactDetails...............
Parameters	: EXEC  [dbo].[usp_GetAll_ClientHiringManagers] @CompanyID=1,@ClientID=1,
				@PageNo = 1,
				@PageSize = 50,
				@SearchString='""',
				@OrderBy= 'ClientContactName',
				@SortBy=0
				
*/
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FirstName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) FROM ClientPartner 
					WHERE ClientID=@ClientID and CompanyID=@CompanyID
			END
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 
		
  		SELECT  ClientPartnerID
					,CM.ClientID
					,FirstName
					,LastName
					,csm.Email
					,PhoneNumber
					,csm.IsActive
					,csm.IsVMSIncluded
					,csm.IsHiringMgrIncluded
					,csm.ServiceFee
					,CSM.ServiceFeeType
					,csm.OrganizationName
					,COUNT(0) OVER() AS TotalCount
	   FROM dbo.ClientPartner csm WITH(NOLOCK)
	   INNER JOIN ClientMaster cm WITH(NOLOCK) ON cm.ClientID=csm.ClientID
	   WHERE csm.CompanyID=@CompanyID
			AND csm.ClientID=@ClientID
			AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
            AND (OrganizationName LIKE '%' + @SearchString + '%' 
					OR  FirstName LIKE '%' + @SearchString + '%' )) 
				 OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))
		ORDER BY 
			CASE WHEN @OrderBy = 'OrganizationName' AND @SortBy=0 THEN csm.OrganizationName  
			END ASC,
			CASE WHEN @OrderBy = 'OrganizationName' AND @SortBy=1 THEN csm.OrganizationName 
			END DESC,
			CASE WHEN @OrderBy = 'FirstName' AND @SortBy=0 THEN csm.FirstName  
			END ASC,
			CASE WHEN @OrderBy = 'FirstName' AND @SortBy=1 THEN csm.FirstName 
			END DESC,
			CASE WHEN @OrderBy = 'Email' AND @SortBy=0 THEN csm.Email  
			END ASC,
			CASE WHEN @OrderBy = 'Email' AND @SortBy=1 THEN csm.Email 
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

