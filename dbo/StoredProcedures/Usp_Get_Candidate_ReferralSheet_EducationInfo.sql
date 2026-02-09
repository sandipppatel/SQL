CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_EducationInfo]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22/02/2017
	-- Description	: Get referal information of candidate 
	-- Parameters	: Exec [Usp_Get_Candidate_ReferralSheet_EducationInfo]
	-- MODIFIED BY	: HARESH KYADA
	-- =============================================
	@CandidateID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Declare @UniqueID varchar(50) =null
		Declare @UserID int=NULL
		-- --- --- --- Set Veterans import UserID from CandidateID -- --- - -- --  -
		select @UniqueID=PortalResumeID from CandidatePortal where CandidateID=@CandidateID and PortalNameID=12		
		Select @UserID=UserID from VeteranUserMaster where VeteranUniqueID=@UniqueID
		-- -- - - --- - -- End of set value - - -- - -- - - -

		-- -- - -- - - Set Military serviceID - - - -- --  -
		DECLARE @VeteranUserEducationID int 
		select @VeteranUserEducationID = VeteranUserEducationID
			from VeteranUserEducation with (nolock) where UserID=@UserID
		-- - -- - - - End of Set value-- - --- -- - - -- -- 

		-- -- - -- Header Info--- - -- - - 
		exec Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
		--- - ---End of header- -- - -- 

		

		SELECT  VE.VeteranUserEducationID
				,UserID
				,VE.CivilianEducationID
				,SchoolName
				,SchoolCompletionDate
				,DegreeCertificate
				,HaveAnySpecialtyID
				,PresentlyEnrolledAnyClassID
				,ApplyFutureStudyID
				,AreaOfInterested
				,VeteranUserEducationPresentStudyingID
				,PresentSchoolName
				,PresentCourseWork
				,DoPlanforGraduateID
				,WhenPlanforGraduate
				,VeteranUserEducationFutureStudyID
				,FutureSchoolName
				,FutureCourseWork
				,ReasonForNeedStudy
				,HavebeenAcceptedIntoSchoolID
				,CEM.CivilianEducationName
			FROM VeteranUserEducation VE WITH (NOLOCK) 
				LEFT JOIN VeteranUserEducationPresentStudying PS  WITH (NOLOCK)
					ON PS.VeteranUserEducationID=VE.VeteranUserEducationID
				LEFT JOIN VeteranUserEducationFutureStudy FS  WITH (NOLOCK)
					ON FS.VeteranUserEducationID=VE.VeteranUserEducationID
				LEFT JOIN CivilianEducationMaster CEM  WITH (NOLOCK)
					ON CEM.CivilianEducationID=VE.CivilianEducationID

			 WHERE UserID=@UserID


		SELECT  VeteranUserEducationSpecialtyID
				,VeteranUserEducationID
				,SpecialtyName
				,HonorReceivedDetail
				,ExtracurricularActivities
		  FROM [dbo].[VeteranUserEducationSpecialty] WITH (NOLOCK) WHERE VeteranUserEducationID = @VeteranUserEducationID

 
		
		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

