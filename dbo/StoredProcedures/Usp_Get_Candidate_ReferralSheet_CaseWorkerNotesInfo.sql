CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_CaseWorkerNotesInfo]
  	-- =============================================
  	-- Author		: Haresh Kyada
  	-- Create date	: 13-02-2017
  	-- Description	: Get candidate refferal info
  	--exec Usp_Get_Candidate_ReferralSheet_CaseWorkerNotesInfo 0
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
  			-- - -- - - - End of Set value-- - --- -- - - -- -- 
  
  		-- -- - -- Header Info--- - -- - - 
  		EXEC Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
  		--- - ---End of header- -- - -- 
  
  		SELECT CWM.CaseWorkerMessagesID,
  				ViaquestNotes,
  				ViaquestSummary,
  				CaseManagerInterviewDate,
  				CandidateInterviewDate,
  				DocumentName,
  				DocumentType,
  				DocumentExtension,
  				DocumentContent,
  				DocumentHTMLContent,
+ 				FollowUpDate,
+ 				ProfileStatusID,
  				CreatedBy,
  				CreatedDate
  				,@CandidateID as UserID				
  			FROM [dbo].[CaseWorkerMessages] CWM 
  				LEFT JOIN [dbo].[CaseWorkerUploadedResume] CWUR WITH(NOLOCK)
  					ON CWM.UserID = CWUR.UserID
  				where cwm.UserID=@UserID
  	END TRY
  	BEGIN CATCH
  		EXEC dbo.Usperrorhandling
  	END CATCH;
  END

GO

