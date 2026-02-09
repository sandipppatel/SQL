CREATE PROCEDURE [Usp_Client_Documents]
	/*
Author		: nikita
Created On	: 29/09/2015
Description	: Client Usp_Client_HiringManagers...............
Parameters	:
			EXEC  [dbo].[Usp_Client_Documents]
				@ClientID=115,
				@DocumentType=2	
				
EXEC  [dbo].[Usp_Client_Documents]
				@PageNo  = 3
				,@PageSize  = 2
				,@ClientID=115	
*/
	 @PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int =null
	,@DocumentType int =0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		if(@PageSize=0)
		begin
		 Select @PageSize=count(0) from ClientDocument
		end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientDocumentID
			   ,FileDocument
			   ,FileType
			   ,FileExtension
			   ,FileName
			   ,DocumentType
			   ,ContractTypeID
			   ,Description
			   ,ClientID
			  ,COUNT(ClientDocumentID) over() AS TotalCount
		 from ClientDocument with (nolock)	 
		where ClientID=@ClientID
			and(
			     (@DocumentType<>0 and @DocumentType=DocumentType)
				  or
				(@DocumentType=0)
			   )	
		ORDER BY ClientDocumentID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

