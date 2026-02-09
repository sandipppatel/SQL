CREATE PROCEDURE [Beta_Usp_IU_RedeploymentConsultantNote]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 24-JAN-2023
	-- Description	: Insert or update Redeployment Consultant Note for individual 
	/*Parameters	: Exec [Beta_Usp_IU_RedeploymentConsultantNote] 
*/
	-- =============================================
	@ID INT = 0
	,@OfferAcceptedID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL	
	,@Notes NVARCHAR(2000) = NULL
	,@CandidateID INT = 0	
	,@IsFileUpdate BIT = 0
	,@CreatedOrModifiedBy INT = 0
	,@CompanyID tinyint = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @TID INT
		IF (@ID = 0)
			BEGIN
				INSERT INTO [dbo].RedeploymentConsultantNote (
					OfferAcceptedID
					,FileDocument
					,FileType
					,FileExtension
					,FileName
					,Notes
					,CandidateID
					,CreatedOrModifiedBy
					,CreatedDate
					,CompanyID
					)
				VALUES (
					@OfferAcceptedID
					,@FileDocument
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,RTRIM(LTRIM(@Notes))
					,@CandidateID
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CompanyID					
					)

				SET @TID = IDENT_CURRENT('RedeploymentConsultantNote')
			END
		ELSE
			BEGIN
				IF @IsFileUpdate=1 
					BEGIN
						UPDATE [dbo].RedeploymentConsultantNote
						SET FileDocument = @FileDocument
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,FileName = RTRIM(LTRIM(@FileName))							
							,Notes = RTRIM(LTRIM(@Notes))							
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()							
						WHERE ID = @ID						
					END
				ELSE
					BEGIN
						UPDATE [dbo].RedeploymentConsultantNote
						SET Notes = @Notes							
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
						WHERE ID = @ID
					END

				SET @TID = @ID
			END		

		SELECT @TID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

