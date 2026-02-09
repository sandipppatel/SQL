CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_PastCivilianEmploymentInfo]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22/02/2017
	-- Description	: GET referral info for candidate
	-- Parameters	: Exec [[Usp_Get_Candidate_ReferralSheet_PastCivilianEmploymentInfo]]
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

		
		DECLARE @VeteranUserPastCivilianEmploymentID INT 
		SELECT @VeteranUserPastCivilianEmploymentID = VeteranUserPastCivilianEmploymentID
			FROM VeteranUserPastCivilianEmployment WITH (NOLOCK) WHERE UserID=@UserID
		-- - -- - - - End of Set value-- - --- -- - - -- -- 

		-- -- - -- Header Info--- - -- - - 
		exec Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
		--- - ---End of header- -- - -- 

		
		

 
		SELECT PCE.VeteranUserPastCivilianEmploymentID
				,UserID
				,HadAnyCivilianEmploymentID
				,CreatedBy
				,CreatedDate
		  FROM [dbo].[VeteranUserPastCivilianEmployment] PCE WITH (NOLOCK)  
		  WHERE UserID=@UserID
 

		SELECT [VeteranUserPastCivilianEmploymentDetailID]
			  ,[VeteranUserPastCivilianEmploymentID]
			  ,[CompanyName]
			  ,[CompanyLocation]
			  ,[PositionName]
			  ,[EmploymentStartDate]
			  ,[EmploymentEndDate]
			  ,[AccomplishmentPosition]
			  ,[MonthlyIncome]=FORMAT(CAST(MonthlyIncome AS DECIMAL(8,2)), 'g15')
		  FROM [dbo].[VeteranUserPastCivilianEmploymentDetail]  WITH (NOLOCK) 
				WHERE VeteranUserPastCivilianEmploymentID=@VeteranUserPastCivilianEmploymentID
 
 
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

