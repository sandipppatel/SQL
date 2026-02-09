CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 21-02-2017
	-- Description	: Get All Record of VeteranUserMaster
	-- Parameters	: Exec [Usp_Get_Candidate_ReferralSheet]  952673
	-- =============================================
	@CandidateID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Declare @UniqueID varchar(50) =null
		Declare @UserID int=0
		-- --- --- --- Set Veterans import UserID from CandidateID -- --- - -- --  -
		select @UniqueID=PortalResumeID from CandidatePortal where CandidateID=@CandidateID and PortalNameID=12		
		Select @UserID=UserID from VeteranUserMaster where VeteranUniqueID=@UniqueID
		-- -- - - --- - -- End of set value - - -- - -- - - -

		-- -- - -- Header Info--- - -- - - 
		exec Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
		--- - ---End of header- -- - -- 

		-- -- - -- - -Personal Info Section - -- - -  --  -

		--Select @UniqueID
		--select * from VeteranUserMaster Where VeteranUniqueID = '67da8795-d92e-44a5-b36c-550bf7b4f5fb'


		SELECT VUM.VeteranUserID,
				VUM.UserID,
				VUM.FirstName,
				VUM.MiddleName,
				VUM.LastName,		
				VUM.PreferredName,				
				isnull(CAST(GM.GenderID AS INT),0) AS GenderID,
				isnull(CAST(HRM.HumanRaceID AS INT),0) AS HumanRaceID,
				isnull(CAST(SBM.ServiceBranchID AS INT),0) AS ServiceBranchID,
				isnull(CAST(PSM.PresentStatusID AS INT),0) AS PresentStatusID,
				VUM.ServiceDate,
				VUM.ServiceCompletingDate,
				AM.Address1,
				CM.CityName,
				SM.StateShortName,
				DisplayDetailAddress=cm.CityName+ ','+ sm.StateShortName
				,ZM.ZIPCode,
				VUM.CellPhone,
				VUM.OtherEmail,
				isnull(CAST(CSM.CareerStartID AS INT),0) AS CareerStartID,
				VUM.IsApprovedByCaseWorker,
				--UM.RoleID,
				CST.CareerStartDate,
				CST.CareerEndDate,
				VUM.ConvictedID,
				VUM.VeteranServiceMasterID,
				VUM.HearAboutVQVeteranServices, 
				VUM.VeteranUniqueID
				,VUR.DocumentName
				,VUR.DocumentType
				,VUR.DocumentContent
				,VUR.DocumentExtension
				,VUR.VeteranUserResumeID
				,VeteranUserEmail=VUM.OtherEmail
				,VUM.VeteranUniqueID
				
				,GM.GenderText
				,HRM.HumanRaceText
				,SBM.ServiceBranchText
				,PSM.PresentStatusText
				,VSM.VeteranServiceText
				,CSM.CareerStartText
				,VUM.ModifiedDate
				,VUM.SecurityClearanceID
				,SecurityClearanceLevelID
				,SecurityTopSecretID
				,SecurityStatusClearanceID
				,StatusActiveORCurrentDate
				,StatusExpiryDate
		FROM  VeteranUserMaster VUM WITH (NOLOCK)  
			LEFT JOIN VeteranUserAddress VUA WITH (NOLOCK) ON VUA.VeteranUserID = VUM.VeteranUserID 
			LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = VUA.AddressID
			LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID
			LEFT JOIN CityMaster CM WITH (NOLOCK) ON ZM.CityID = CM.CityID
			LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
			LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID = VUM.GenderID
			LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID = VUM.HumanRaceID
			LEFT JOIN ServiceBranchMaster SBM WITH (NOLOCK) ON SBM.ServiceBranchID = VUM.ServiceBranchID
			LEFT JOIN PresentStatusMaster PSM WITH (NOLOCK) ON PSM.PresentStatusID = VUM.PresentStatusID
			LEFT JOIN CareerStartMaster CSM WITH (NOLOCK) ON CSM.CareerStartID = VUM.CareerStartID
			LEFT JOIN CareerStartTXN CST WITH (NOLOCK) ON CST.VeteranUserID = VUM.VeteranUserID
			LEFT JOIN VeteranUserResume VUR WITH (NOLOCK) ON VUR.VeteranUserID = VUM.VeteranUserID
			LEFT JOIN VeteranServiceMaster VSM WITH (NOLOCK) ON VSM.VeteranServiceMasterID = VUM.VeteranServiceMasterID
			LEFT JOIN VeteranSecurityClearance SC WITH (NOLOCK)  
				ON SC.userID = VUM.userID
			
		WHERE  
			VUM.VeteranUniqueID = @UniqueID
		-- - -- - -- -End of Personal Info-- - - -- - -- -- - - -
				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

