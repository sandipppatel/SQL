


CREATE PROCEDURE [Beta_usp_GetAll_PhoneTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.PhoneTypeMaster
	--Parameters	: Exec [usp_GetAll_PhoneTypeMaster] 
		
-- =============================================
  @CompanyID tinyint=1
 ,@PageNo int=1
 ,@PageSize int=0 
 ,@SearchString varchar(100)=null
 ,@OrderBy varchar(100)=N'PhoneTypeText'
 ,@SortBy bit=0--desc=0 ,Asc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		IF(@PageSize=0)
			BEGIN
				SELECT @PageSize=Count(0) FROM [dbo].IntensityMaster
			END
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 
		
  		SELECT PTM.PhoneTypeID,
				PTM.PhoneTypeText,
				COUNT(0) over() AS TotalCount
		FROM [dbo].PhoneTypeMaster PTM WITH(NOLOCK)			
		WHERE CompanyID=@CompanyID 
		AND ( 
			((@SearchString<>'' 
				and @SearchString is not null )
				and PTM.PhoneTypeText like '%'+@SearchString+'%')
			or ((@SearchString is null or @SearchString = '') and (1=1)))
		ORDER BY
					CASE WHEN @OrderBy = 'PhoneTypeText' and @SortBy=1 
							THEN PTM.PhoneTypeText
						END ASC,
					CASE WHEN @OrderBy = 'PhoneTypeText' and @SortBy=0 
							THEN PTM.PhoneTypeText
						END DESC		
				Offset @firstRecord rows
			Fetch Next @pageSize rows only 
				option (recompile);
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

