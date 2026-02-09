


CREATE PROCEDURE [Beta_usp_GetAll_CallScriptMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017		
	-- Description	: Get All Record of dbo.CallScriptMaster
	--Parameters	: Exec [usp_GetAll_CallScriptMaster] 		
-- =============================================
@CompanyID tinyint=1
,@PageNo int=1
,@PageSize int=0 
,@SearchString varchar(100)=null
,@OrderBy varchar(100)=N'CallScriptTitle'
,@SortBy bit=0--desc=0 ,Asc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		if(@PageSize=0)
			begin
				Select @PageSize=Count(0) from CallScriptMaster
			end
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 
		
		

  		Select csm.CallScriptID
			   ,csm.CallScriptTitle
			   ,csm.CallScriptDescription
			   ,csm.CompanyID 
			   ,cm.CompanyName
			   ,COUNT(0) over() AS TotalCount
	   From dbo.CallScriptMaster csm WITH(NOLOCK)
	   inner join CompanyMaster cm WITH(NOLOCK) on cm.CompanyID=csm.CompanyID
		where CSM.CompanyID=@CompanyID 
		AND (
			(@SearchString<>'' 
				and @SearchString is not null )
				and csm.CallScriptTitle like '%'+@SearchString+'%'
			or ((@SearchString is null or @SearchString = '') and (1=1)))
		Order by 
					CASE WHEN @OrderBy = 'CallScriptTitle' and @SortBy=1 THEN csm.CallScriptTitle  
						END ASC,
					CASE WHEN @OrderBy = 'CallScriptTitle' and @SortBy=0 THEN csm.CallScriptTitle 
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

