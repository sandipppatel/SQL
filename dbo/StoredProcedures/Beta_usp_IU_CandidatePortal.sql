CREATE PROCEDURE [Beta_usp_IU_CandidatePortal]
(
	@PortalNameID INT
	,@CandidateID INT		
	,@PortalResumeID VARCHAR(50)	
)
AS
BEGIN
	BEGIN TRY
		IF NOT EXISTS(SELECT 1 FROM CandidatePortal WITH(NOLOCK) WHERE CandidateID=@CandidateID)
			BEGIN
				DECLARE @CreatedDate Datetime,@CreatedBy INT=55,@CompanyID TINYINT=1

				SELECT @CreatedDate =CreatedDate,@CreatedBy=CreatedBy,@CompanyID=CompanyID FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID
				INSERT INTO [DBO].[CandidatePortal] (
					PortalName
					,PortalResumeID
					,CandidateID
					,CreatedBy
					,CreatedDate
					,PortalNameID
					,DateOfReferral
					,ProfileUrl
					,CompanyID
					)
				VALUES (
					''
					,@PortalResumeID
					,@CandidateID
					,@CreatedBy
					,@CreatedDate
					,@PortalNameID
					,NULL
					,NULL
					,@CompanyID
				)			
			END
		ELSE
			BEGIN
				UPDATE [CandidatePortal] SET  PortalResumeID=@PortalResumeID
					WHERE CandidateID=@CandidateID
			END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

