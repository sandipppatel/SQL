CREATE PROCEDURE [Beta_usp_Update_MedicalDegress]
-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 4-02-2019
	-- Description	: Update Medical Degress
	-- Parameters	: Exec 
						
-- =============================================
	@ResumeID INT =0,
	@MedicalDegree varchar(255) =NULL,
	@CompanyID TinyINT=0
AS
BEGIN
	BEGIN TRY	
	SET NOCOUNT ON;
		DECLARE @CEID INT=0;

		IF EXISTS(SELECT CandidateEducationID from  ResumeEducation WITH(NOLOCK) where ResumeID=@ResumeID AND CompanyID=@CompanyID)
		BEGIN
			SET @CEID=(SELECT CandidateEducationID from  ResumeEducation WITH(NOLOCK) where ResumeID=@ResumeID AND CompanyID=@CompanyID)
		END

  		IF EXISTS (SELECT CandidateEducationID from ResumeEducation WITH(NOLOCK) where   CandidateEducationID=@CEID AND CompanyID=@CompanyID)
			BEGIN
			UPDATE [dbo].[ResumeEducation]
			SET 
				MedicalDegree = @MedicalDegree
			WHERE CandidateEducationID=@CEID
			AND CompanyID=@CompanyID

		END
		ELSE
		BEGIN
			INSERT INTO [dbo].[ResumeEducation](IsGraduate, MedicalDegree, CompanyID) VALUES(0,@MedicalDegree, @CompanyID)
		END
		DELETE FROM CandidateFlag where CandidateID=(Select CandidateID FROM CandidateResume WITH (NOLOCK) where ResumeID=@ResumeID) AND FlagID=22
		
		SELECT @CEID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

