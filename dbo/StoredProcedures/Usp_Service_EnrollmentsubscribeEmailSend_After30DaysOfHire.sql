


CREATE PROCEDURE  [dbo].[Usp_Service_EnrollmentsubscribeEmailSend_After30DaysOfHire] 
/*
	Author		:	Shailesh Desai
	Update date	:	23-02-2021
	Description	:	Get HIRED Candidate (includes only Hired status not any other status like terminated or project completed) list details.
					Service will run Daily 8:00 AM EST 			
 	Parameters	:	Exec [Usp_Service_EnrollmentsubscribeEmailSend_After30DaysOfHire]   
	Updated On	: 07 March 2023
					Disable notifications requested by Donna Brickey on 6 March 2023 - Commented by Bhavesh, Shailesh	
*/
--Declare
	 
AS       
BEGIN          	
	BEGIN TRY			
		SET NOCOUNT ON		
		
		IF OBJECT_ID('tempdb..#tblCandidate')IS NOT NULL
				BEGIN
						DROP TABLE #tblCandidate
				END
		DECLARE @minCan INT
        DECLARE @maxCan INT
        DECLARE @CandidateID INT=0
        Declare @Emailto varchar(255) = null
		Declare @FirstName varchar(255) = null
		DECLARE @EmailSubjects varchar(255) = null

;WITH CTE AS(
		SELECT 
			CC.CandidateID,
			CC.Email,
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
		WHERE --(DATEDIFF(Day, E.EmploymentStartDate, GetDate()) = 30 AND 
				DATEPART(month,E.EmploymentStartDate) = DATEPART(month,getdate() - 1)
				AND DATEPART(YEAR,E.EmploymentStartDate) = DATEPART(YEAR,getdate())
				AND OAM.HiringStatusID = 2 
				AND EPSM.EmploymentProjectStatusMasterID  IN (1,10,11)
				AND SS.ActionID =  7 								
				AND Ms.ActionTaken = 7
				AND CM.ClientID <> 110
				AND CM.ClientAccountTypeID = 1
		ORDER BY E.EmploymentStartDate OFFSET 0 ROWS)

		SELECT * 
		,ROW_NUMBER() over (order by CandidateID) as rowid 
		INTO #tblCandidate
		FROM CTE

		--SELECT * FROM #tblCandidate

		-- Comment Below Code on 07 March 2023 Disable notifications requested by Donna Brickey on 6 March 2023 - Commented by Bhavesh, Shailesh
		--SELECT @minCan = 1, @maxCan = COUNT(rowid)
  --           FROM #tblCandidate
  --           WHILE (@maxCan >= @minCan)
  --                         BEGIN
  --                               SELECT @CandidateID = CandidateID,@Emailto = Email ,@FirstName = CandidateName 
  --                               FROM #tblCandidate
  --                               WHERE rowId = @maxCan

		--						 DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;
									 
		--							SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/EnrollmentEmailHire30Days.cshtml'
		--							AND CompanyID = 1									 

		--							-- SET @EmailSubjects = 'enroll for insurance';

		--							 SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@FirstName,''))	

		--							 --SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#boongroupurl#','https://www.sourcepros.com/righttorepresent/Acknowledge/BoonGroupEnrollment?sp=' + [dbo].[Encrypt]('CompanyID=1&cID=' + LTRIM(RTRIM(STR(@CandidateID))),'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
		--							SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#enrollmentformUrl#','https://www.rangam.com/insurance/benefit-plans')

  --                               IF(@CandidateID <> 0)
  --                                      BEGIN
		--									DECLARE @ATTACH AS Beta_AttachmentType;

  --                                             EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
		--										  @FromEmailID = 1,
		--										  @EmailTo = @EmailTo,
		--										  @EmailSubject = @EmailSubjects,
		--										  @EmailBody = @EmailBodyCandidate,
		--										  @EmailSentTypeID = 1,
		--										  @CandidateID = @CandidateID,
		--										  @RequirementID = NULL,
		--										  @UserID = 55,
		--										  @EmailReceiveFromSvcID = NULL,
		--										  @EmailStatusID = NULL,
		--										  @IsInstantMail = 0,
		--										  @CompanyID = 1,
		--										  @ATTACH = @ATTACH;
		--									END

  --                               SET @CandidateID = 0

  --                               SET @maxCan = @maxCan - 1                           

  --                         END       
		/*END Disable notifications requested by Donna Brickey on 6 March 2023 - Commented by Bhavesh, Shailesh*/      

		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

