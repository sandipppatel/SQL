




CREATE PROCEDURE [Beta_Usp_GetAll_ClientInteraction]
	/*
Author		: Shailesh Desai
Created On	: 08/Oct/2018
Description	: Client Beta_Usp_GetAll_ClientInteraction...............
Parameters	:
			EXEC  [dbo].[Beta_Usp_GetAll_ClientInteraction]
				@ClientID=115,
				
				
EXEC  [dbo].[Beta_Usp_GetAll_ClientInteraction]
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
		 Select @PageSize=count(0) from ClientInteraction
		end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientInteractionID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID
					,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientInteraction.CreatedBy)
					,CreatedDate
					,Count(1)Over() as TotalCount			
		FROM ClientInteraction WITH (NOLOCK)
		WHERE ClientID=@ClientID AND CompanyID=@CompanyID
		AND((@SearchString <> '' AND @SearchString IS NOT NULL)
				AND [Description] LIKE '%' + @SearchString + '%'
				OR ((@SearchString IS NULL OR @SearchString = '')
				AND (1 = 1)
				))
						
		ORDER BY ClientInteractionID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

