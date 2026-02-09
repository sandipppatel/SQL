CREATE PROCEDURE [Usp_Service_EmploymentWorkersCompORLiabilityInsExpiryMail]
/*
	Author		:	Haresh 
	Created date:	24-Aug-2015
	Description	:	Get Employment Workes Compansation or Liability  Check list details...................
 	Parameters	:	Exec [usp_EmploymentWorkersCompORLiabilityInsExpiryMail]
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

		
						SELECT  S.SelectionID 
						,Emp.EmploymentOATXNID
						,ROW_NUMBER() OVER (
							ORDER BY S.SelectionID ASC
							) AS 'Rownum'
						,CM.FirstName + ' ' + CM.LastName AS 'Candidate Name'
						,CM.Email AS 'Email'
						,CONVERT(VARCHAR(25), EWCL.LiabilityInsuranceExpiry, 101) AS 'Liability Insurance Expiry'
						,CONVERT(VARCHAR(25), EWCL.WorkersCompensationExpiry, 101) AS 'Workers Compensation Expiry'
								
							FROM Selection S WITH(NOLOCK)
							INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
							INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
							INNER JOIN Requirementmaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
							INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
							INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
							INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
							INNER JOIN EmploymentWorkersCompORLiabilityIns EWCL WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
							WHERE OAM.HiringStatusID = 2
								AND RM.ClientID<>110
								AND (
									(datepart(mm, EWCL.WorkersCompensationExpiry) = datepart(month, DATEADD(month, 1, GETDATE()))) --1
									AND (datepart(YEAR, EWCL.WorkersCompensationExpiry) = datepart(YEAR, DATEADD(MONTH, 1, GETDATE())))
									)
								OR (
									(datepart(month, EWCL.LiabilityInsuranceExpiry) = datepart(month, DATEADD(month, 1, GETDATE()))) --1
									AND (datepart(YEAR, EWCL.LiabilityInsuranceExpiry) = datepart(YEAR, DATEADD(month, 1, GETDATE())))
									)
							
				
			
		--	END
		--END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

