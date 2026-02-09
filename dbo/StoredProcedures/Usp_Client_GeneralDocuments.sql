CREATE PROCEDURE [Usp_Client_GeneralDocuments]
	/*
Author		: Shailesh Desai
Created On	: 31/08/2017
Description	: Client Usp_Client_GeneralDocuments...............
Parameters	:
			EXEC  [dbo].[Usp_Client_GeneralDocuments]
				@ClientID=115,
				
				
EXEC  [dbo].[Usp_Client_GeneralDocuments]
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
		 Select @PageSize=count(0) from ClientGeneralDocument
		end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientGeneralDocumentID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,[Description]
					,ClientID
					,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientGeneralDocument.CreatedBy)
					,CreatedDate	
					,Count(1)Over() as TotalCount			
		FROM ClientGeneralDocument WITH (NOLOCK)
		WHERE ClientID=@ClientID	 
		
		ORDER BY ClientGeneralDocumentID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

