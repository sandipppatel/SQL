



CREATE PROCEDURE [usp_GetAll_ClientPartner]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 14-07-2016
-- Description	: Get All Record of dbo.ClientPartner
-- Parameters	: Exec [usp_GetAll_ClientPartner] 
		
-- =============================================
  @PageNo INT=1
 ,@PageSize INT=0 
 ,@ClientID VARCHAR(100)=NULL
 ,@OrderBy VARCHAR(100)=N'Email'
 ,@SortBy BIT=0--desc=0 ,Asc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=COUNT(0) FROM ClientPartner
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
					,CSM.OrganizationName
					,COUNT(0) OVER() AS TotalCount
	   FROM dbo.ClientPartner csm WITH(NOLOCK)
	   INNER JOIN ClientMaster cm WITH(NOLOCK) ON cm.ClientID=csm.ClientID
	   WHERE 
			((@ClientID<>'' 
				AND @ClientID IS NOT NULL )
				AND CM.ClientID = @ClientID)
			OR ((@ClientID IS NULL OR @ClientID = '') AND (1=1))
		ORDER BY 
					CASE WHEN @OrderBy = 'Email' AND @SortBy=1 THEN csm.Email  
						END ASC,
					CASE WHEN @OrderBy = 'Email' AND @SortBy=0 THEN csm.Email 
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

