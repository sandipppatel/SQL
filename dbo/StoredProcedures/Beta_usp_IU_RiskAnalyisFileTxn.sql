

CREATE PROCEDURE [Beta_usp_IU_RiskAnalyisFileTxn]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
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
,@CompanyID TINYINT=NULL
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
						,CompanyID 
					)
					values(
						@RiskAnalyisID,
						isnull(@FileExtension,''),
						isnull(@FileName,''),
						isnull(@FileType,''),
						@FileContent
						,@CompanyID 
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
							,CompanyID=@CompanyID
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

