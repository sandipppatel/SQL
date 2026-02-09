


CREATE PROCEDURE [usp_HR_ExtensionMail]
	/*
Author		: Haresh
Updated On	: 24/12/2015
Description : usp_HR_ExtensionMail Details... 
Parameters	: Exec [usp_HR_ExtensionMail]  1868,145537
 */
	(
	@EmploymentOATXNID int=0
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
			SELECT  S.SelectionID
					,S.CandidateID
					,S.RequirementID
					,RM.ClientID 
					,eoTXN.EmploymentOATXNID -- change made by nehal
					,OfferAcceptedStartDate=CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
					,EndDate=CONVERT(VARCHAR(15),a.EmploymentExpectedEndDate ,101)
					,cm.Email
					,CandidateName=cm.FirstName
					,client.ClientName
					,rc.ResourceCoordinatorEmail
					,TLEmail.UserEmail AS TeamLeadEmail
					FROM Selection S WITH(NOLOCK)
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						INNER JOIN ClientMaster client WITH(NOLOCK) 
							ON client.ClientID=rm.ClientID

						INNER JOIN CandidateMaster CM WITH(NOLOCK) 
							ON CM.CandidateID=S.CandidateID

						INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
							ON RUT.RequirementID=RM.RequirementID
						INNER JOIN UserMaster TLEmail WITH(NOLOCK)
								ON TLEmail.UserID = RUT.TeamLead
														
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
						INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
						
						LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
						LEFT JOIN Employment EMP WITH(NOLOCK)
							ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID						
						LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
							RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
							FROM EmploymentEnd 				
							) a ON a.EmploymentOATXNID = eoTXN.EmploymentOATXNID	AND destrank=1
						left join (Select RCUM.UserID,rcuctxn.ClientAccountTypeID
							, rcfm.Email as 'ResourceCoordinatorEmail'
							,RCUM.DisplayUserName as 'RCDisplayUserName'
							from UserMaster RCUM with(nolock) 
								left outer join UserCompanyTxn rcuctxn with(nolock) on rcuctxn.UserID=RCUM.UserID 	
								left outer join FromEmailMaster rcfm with(nolock) on rcfm.FromEmailID=rcuctxn.FromEmailID						
							where  RCUM.IsActive=1 ) as rc
								on rc.UserID=case when rut.AccountManager is null then rut.ResourceCoordinator else rut.AccountManager end  and rc.ClientAccountTypeID=client.ClientAccountTypeID
		
					 WHERE eoTXN.EmploymentOATXNID=@EmploymentOATXNID
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

