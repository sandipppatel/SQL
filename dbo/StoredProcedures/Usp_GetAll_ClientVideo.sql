




CREATE PROCEDURE [Usp_GetAll_ClientVideo]
	/*
Author		: Shailesh Desai
Created On	: 26-Sept-17
Description	: Client Usp_GetAll_ClientVideo...............
Parameters	:
			EXEC  [dbo].[Usp_GetAll_ClientVideo]
				@ClientID=115,
				
				
EXEC  [dbo].[Usp_GetAll_ClientVideo]
				@PageNo  = 3
				,@PageSize  = 2
				,@ClientID=115	
*/
	 @PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int =null
	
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
		WHERE ClientID=@ClientID	 
		
		ORDER BY ClientVideoID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

