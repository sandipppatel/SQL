

CREATE PROCEDURE [Beta_Usp_Career_Get_CandidateHireDetails]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 10-Feb-2021
-- Description: Get Candidate Insurance Attachment
-- Parameters	:	Exec [Beta_Usp_Career_Get_CandidateHireDetails]  1
-- =============================================
	@CandidateID INT = 0
	,@SelectionID INT= 0
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		SELECT 	DISTINCT 
			S.SelectionID				
			,EmploymentStartDate = OAM.OfferAcceptedStartDate
			,CM.CandidateID
            ,CM.FirstName
            ,CM.LastName
            ,CM.MiddleName
            ,CM.Prefix
            ,CM.SSN AS CMSSN
            ,CM.Email
			,CM.Birthdate
			,am.AddressID
            ,ISNULL(am.Address1, '') AS 'Address1'
            ,ISNULL(am.Address2, '') AS 'Address2'
            ,zm.ZIPCodeID AS 'ZIPCodeID'
            ,ISNULL(zm.ZIPCode, '') AS 'ZIPCode'
			,cmm.CityName
			,sm.StateName    
			,E.EmploymentType as EmploymentType
			,ConsultantType=CASE WHEN  C.ClientID <>110 THEN 2 ELSE 1 END      
		FROM Selection S WITH(NOLOCK)
			INNER JOIN SingleSelection SS WITH(NOLOCK)
				ON S.SelectionID=SS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)					
				ON CM.CandidateID=S.CandidateID			
			INNER JOIN MultipleSelection MS WITH(NOLOCK)					
				ON MS.SelectionID=S.SelectionID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)					
				ON OAT.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)					
				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					
				ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID	
			LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
			LEFT Join ClientMaster C with(NOLOCK) ON RM.ClientID=C.ClientID		
			LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
				LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOTxn.EmploymentOATXNID
				LEFT JOIN CandidateContactTxn cct WITH (NOLOCK) ON cct.CandidateID = CM.CandidateID
                  LEFT JOIN AddressMaster am WITH (NOLOCK) ON am.AddressID = cct.AddressID
                  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
                  LEFT JOIN CityMaster cmm WITH (NOLOCK) ON cmm.CityID = zm.CityID
                  LEFT JOIN StateMaster sm WITH (NOLOCK) ON sm.StateID = cmm.StateID
                  LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON CNM.CountryID = sm.CountryID
			WHERE SS.ActionID = 7 
					AND MS.ActionTaken = 7 
					AND S.CandidateID = @CandidateID
					AND S.SelectionID = @SelectionID

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

