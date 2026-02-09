




CREATE PROCEDURE [Beta_Usp_GetAll_ClientVideo]
	/*
Author		: Shailesh Desai
Created On	: 09-Oct-18
Description	: Client Beta_Usp_GetAll_ClientVideo...............
Parameters	:
			EXEC  [dbo].[Beta_Usp_GetAll_ClientVideo]
				@ClientID=115,
				
				
EXEC  [dbo].[Beta_Usp_GetAll_ClientVideo]
				@PageNo  = 3
				,@PageSize  = 2
				,@ClientID=115	
*/
	 @CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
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
		 Select @PageSize=count(0) from ClientVideo
		end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientVideoID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID
					,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientVideo.CreatedBy)
					,CreatedDate
					,Count(1)Over() as TotalCount			
		FROM ClientVideo WITH (NOLOCK)
		WHERE ClientID=@ClientID AND CompanyID=@CompanyID
				AND((@SearchString <> '' AND @SearchString IS NOT NULL)
				AND [Description] LIKE '%' + @SearchString + '%'
				OR ((@SearchString IS NULL OR @SearchString = '')
				AND (1 = 1)
				)) 
		
		ORDER BY ClientVideoID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

