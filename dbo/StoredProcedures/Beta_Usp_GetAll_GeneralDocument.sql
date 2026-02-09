CREATE PROCEDURE [Beta_Usp_GetAll_GeneralDocument]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 05-03-2019
	-- Description	: Get All GeneralDocument
	--Parameters	: Exec [Beta_Usp_GetAll_GeneralDocument] @GeneralDocumentsID=1
	-- =============================================	
	@PageNo INT = 1
	,@PageSize INT = 20
	,@OrderBy varchar(50)='GeneralDocumentsID'
	,@SortBy BIT = 1 --Asc=0 ,desc=1	
	,@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		declare  @firstRecord int	
		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT		GeneralDocumentsID, 
					DocumentTitle, 
					Description, 
					InUse, 
					FileName,
					FileType, 
					FileExtension, 
					FileContent, 
					FileUploadedDate,
					UM.DisplayUserName,
					Count(1)Over() as TotalCount			
		FROM GeneralDocuments GD WITH (NOLOCK) 
		INNER JOIN UserMaster UM WITH (NOLOCK) ON GD.FileUploadedBy = UM.UserID
		WHERE GD.CompanyID = @CompanyID
		
		ORDER BY CASE 
				WHEN @OrderBy = 'GeneralDocumentsID'
					AND @SortBy = 0
					THEN GeneralDocumentsID
				END ASC
			,CASE 
				WHEN @OrderBy = 'GeneralDocumentsID'
					AND @SortBy = 1
					THEN GeneralDocumentsID
				END DESC
			,CASE 
				WHEN @OrderBy = 'DocumentTitle'
					AND @SortBy = 0
					THEN DocumentTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'DocumentTitle'
					AND @SortBy = 1
					THEN DocumentTitle
				END DESC
		
			

		 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

