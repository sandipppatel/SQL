
CREATE PROCEDURE [Beta_Usp_Career_Get_CandidateeShieldScreeningAuthorization]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 25-Feb-2021
-- Description: Get Candidate Shield Screening Authorization
-- Parameters	:	Exec [Beta_Usp_Career_Get_CandidateeShieldScreeningAuthorization]  1
-- =============================================
	@CandidateID INT = 0
	,@SelectionID INT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
			CandidateID
			,Name
			,PrintedFullName
			,CurrentEmployeeContact
			,CurrentEmployeeNotContact
			,SummaryRight
			,Email
			,EmailInitial
			,MailingAddress
			,SSN
			,DOB
			,LicenseNo
			,StateIssuer
			,CompanyID
			,Acknowledged
			,FileName
			,FileContent
			,DocumentExtension
			,DocumentType
			,CreatedDate
			,PrimarySignature
			,SecondarySignature
		FROM CandidateeShieldScreeningAuthorization WITH(NOLOCK)
		WHERE CandidateID = @CandidateID AND SelectionID=@SelectionID
	

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

