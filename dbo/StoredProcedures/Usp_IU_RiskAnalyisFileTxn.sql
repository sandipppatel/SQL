

CREATE PROCEDURE [Usp_IU_RiskAnalyisFileTxn]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 5-17-2016
	-- Description	: Insert or update RiskAnalyisFile for individual 
	/*Parameters	: Exec [Usp_IU_RiskAnalyisFileTxn] 
*/
	-- =============================================
	 -- @RiskAnalyisFileTxnID INT=0
      @RiskAnalyisID INT=0
      ,@FileName varchar(255)=''
      ,@FileType varchar(255)=''
	 ,@FileExtension varchar(255)=''
      ,@FileContent varbinary(Max)=NULL
      ,@FileUploadedDate bit=0


	 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@FileContent IS NOT NULL )
		BEGIN
			IF ( @RiskAnalyisID IS NOT NULL )  
			BEGIN
					Insert into RiskAnalysisFileTxn
					(
						RiskAnalyisID,
						FileExtension,
						FileName,
						FileType,
						FileContent
					)
					values(
						@RiskAnalyisID,
						isnull(@FileExtension,''),
						isnull(@FileName,''),
						isnull(@FileType,''),
						@FileContent
					)
					SET @ID = IDENT_CURRENT('RiskAnalysisFileTxn')
					select @ID
				END
				ELSE
				BEGIN
				
					Update RiskAnalysisFileTxn
					set FileName=isnull(@FileName,''),
						FileExtension=isnull(@FileExtension,''),
						FileType=isnull(@FileType,''),
						FileContent=@FileContent
						 where RiskAnalyisID=@RiskAnalyisID
					SET @ID = @RiskAnalyisID
				END
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

