




CREATE PROCEDURE [Beta_usp_GetAll_ClientDocument]
	/*
Author		: HARESH KYADA
Created On	: 09/22/2017
Description	: Client HR Documents...............				
EXEC Beta_usp_GetAll_ClientDocument 1,31,0,0,null,'DocumentType',0,2
*/
	@CompanyID TINYINT=NULL
	,@ClientID int =null
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DocumentType'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@DocumentType int =NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		IF @PageNo=0
			SET @PageNo=1
		if(@PageSize=0)
			begin
				Select @PageSize=count(0) from ClientDocument CD WITH(NOLOCK) 
				WHERE ((@ClientID>0 AND CD.ClientID=@ClientID) OR 1=1)
					AND ((@DocumentType>0 AND CD.DocumentType=@DocumentType) OR 1=1)
			end

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT ClientDocumentID
			   ,FileType
			   ,FileExtension
			   ,[FileName]
			   ,DocumentType
			   ,ContractTypeID
			   ,[Description]
			   ,ClientID
			   ,FileDocument
			   ,CreatedDate=convert(varchar(12),CreatedDate,101)
			  ,COUNT(ClientDocumentID) over() AS TotalCount
		from ClientDocument with (nolock)	 
		where CompanyID=@CompanyID AND ClientID=@ClientID
			and(
			     (@DocumentType is not null AND @DocumentType<>0 and @DocumentType=DocumentType)
				  or
				(isnull(@DocumentType,0)=0)
			   )	
			AND(
				(
					@SearchString <> '' --and  @SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND FileName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY ClientDocumentID DESC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

