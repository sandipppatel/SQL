




CREATE PROCEDURE [Usp_GetAll_ClientInteraction]
	/*
Author		: Shailesh Desai
Created On	: 31/08/2017
Description	: Client Usp_GetAll_ClientInteraction...............
Parameters	:
			EXEC  [dbo].[Usp_GetAll_ClientInteraction]
				@ClientID=115,
				
				
EXEC  [dbo].[Usp_GetAll_ClientInteraction]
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
		WHERE ClientID=@ClientID	 
		
		ORDER BY ClientInteractionID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

