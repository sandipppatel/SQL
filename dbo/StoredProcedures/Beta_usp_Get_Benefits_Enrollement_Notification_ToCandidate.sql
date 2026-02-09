CREATE PROCEDURE [Beta_usp_Get_Benefits_Enrollement_Notification_ToCandidate]
--Author		: Haresh Kyada
--Updated On	: 09/16/2021
--Description	: Start email to candidate
--Parameters	: Exec [Beta_usp_Get__Benefits_Enrollement_Notification_ToCandidate]  3244911,1081,1,1
( @SelectionID INT = NULL)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		IF OBJECT_ID('tempdb..#tblCandidate')IS NOT NULL
				BEGIN
						DROP TABLE #tblCandidate
				END
		DECLARE @CandidateID INT=0,@RequirementID INT=0
        Declare @Emailto varchar(255) = null
		Declare @FirstName varchar(255) = null
		DECLARE @EmailSubjects varchar(255) = null

;WITH CTE AS(
		SELECT 
			CC.CandidateID,
			CC.Email,
			S.RequirementID,
			ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName		
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)							ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)				ON RM.RequirementID=S.RequirementID							
			INNER JOIN ClientMaster CM WITH(NOLOCK)						ON CM.ClientID=RM.ClientID										
			INNER JOIN CandidateMaster CC WITH(NOLOCK)					ON CC.CandidateID=S.CandidateID
			left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CC.CandidateID
			INNER JOIN SingleSelection SS WITH(NOLOCK)					ON SS.SelectionID=S.SelectionID			
			INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)	ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN Employment E WITH (NOLOCK)					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID			
			LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID							
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
		WHERE OAM.HiringStatusID = 2 
				AND EPSM.EmploymentProjectStatusMasterID  IN (1,10,11)
				AND SS.ActionID =  7 								
				AND Ms.ActionTaken = 7
				AND CM.ClientID <> 110
				AND CM.ClientAccountTypeID = 1
				AND SS.SelectionID=@SelectionID
		ORDER BY E.EmploymentStartDate OFFSET 0 ROWS)

		SELECT * 
		,ROW_NUMBER() over (order by CandidateID) as rowid 
		INTO #tblCandidate
		FROM CTE

	
                                 SELECT @CandidateID = CandidateID,@Emailto = Email ,@FirstName = CandidateName,@RequirementID=RequirementID
                                 FROM #tblCandidate
                                 
								 DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;
									 
									SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/EnrollmentEmailHire30Days.cshtml'
									AND CompanyID = 1									 
									SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@FirstName,''))	
									SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#enrollmentformUrl#','https://www.rangam.com/insurance/benefit-plans')

                                 IF(@CandidateID <> 0)
                                        BEGIN
											
                                               select 
												  FromEmailID = 1,
												  EmailTo = @EmailTo,
												  EmailSubject = @EmailSubjects,
												  EmailBody = @EmailBodyCandidate,
												  EmailSentTypeID = 15,
												  CandidateID = @CandidateID,
												  RequirementID = @RequirementID,
												  UserID = 55,
												  EmailReceiveFromSvcID = NULL,
												  EmailStatusID = NULL,
												  IsInstantMail = 0,
												  CompanyID = 1
												  
											END

	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

