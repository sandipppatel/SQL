CREATE PROCEDURE [Beta_Usp_Career_Candidate_ResumeByEmailOrPassword] 

/*
Author		:	Vaibhavi Raval
Created ON.	:	13/03/2019
Description :	Candidate Resume for individual candidate by email and password
Parameter	:	exec [Beta_Usp_Career_Candidate_ResumeByEmailOrPassword] 'shaileshdesai@rangam.com' N'shaileshdesaitest@rangam.com',N'f282xkRfX1YbB1t3zcJzWw=='   
Change history ------------------------------------------------------------------
SR.no     Date          changed by      Reason                      
1         11/04/2022    Sunil Jadhav    Fixed Error from error handaling table ( Er_ID 318361) 
2         23/06/2022    Sunil Jadhav    Riverted ther change in ErDr UDF paramter  
3		  14/March/2023 Shailesh Desai	Change password to password hash for security : feedback by Pfizer
4		  17/March/2023 Sandip Patel	DNC, Unsubscribe and Unsubscribe SMS, Not hireable candidate can not be reset password and login.
*/

@Email    NVARCHAR(255) = NULL,
@Password NVARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
           SET NOCOUNT ON;
           DECLARE @SSN NVARCHAR(100)= NULL, @EmploymentOATXNID INT  = 0, @ContractTypeID INT = 0, @ClientID INT = 0,@ConsultantType INT=0,@EmploymentType INT=0;
		   
		   --IF @Password IS NOT NULL AND @Password <> ''
		   --BEGIN
     --        SET @SSN =
     --        (
     --            SELECT [dbo].udf_EncryDecry(@Password, 0)
     --        );
		   --END
		   SELECT TOP 1  @EmploymentOATXNID = EmploymentOATXNID, @ContractTypeID= OAM.ContractTypeID, @ClientID = RM.ClientID
				FROM CandidateMaster CM WITH (NOLOCK) 
					INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
														  AND SS.actionid = Ms.ActionTaken
					LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID					
				WHERE Ms.ActionTaken = 7
					 AND SS.Actionid = 7
					 AND CM.Email = @Email
					 AND OAM.HiringStatusID = 1;
				
				SELECT TOP 1  
					 @ConsultantType= CASE WHEN RM.ClientID=110 THEN 1 ELSE 2 END
					,@EmploymentType = CASE WHEN E.EmploymentType IS NULL OR E.EmploymentType=0 THEN 1 ELSE E.EmploymentType END
		 		FROM CandidateMaster CM WITH (NOLOCK) 
					INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
														  AND SS.actionid = Ms.ActionTaken
					LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID	
					LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID =	EOAT.EmploymentOATXNID	
				WHERE Ms.ActionTaken = 7
					 AND SS.ActionID = 7
					 AND CM.Email = @Email
					 ORDER BY S.SelectionID DESC ;

 
             IF @SSN IS NOT NULL AND @SSN <> '' AND LEN(@SSN) = 4
                 BEGIN
                     SELECT DISTINCT
                            cand.CandidateID,
                            cand.FirstName,
                            cand.LastName,
                            cand.MiddleName,
                            cand.Email,
                            IsHired = CASE
                                          WHEN Hired.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END,
                            cp.PortalNameID,
                            PNM.PortalNameText,
                            cp.PortalID,
                            cand.SSN,
					   @EmploymentOATXNID AS EmploymentOATXNID,
					   @ContractTypeID AS ContractTypeID,
					   @ClientID AS ClientID,
					   JobAlertCount = (select COUNT(*) From JobAlertMaster where Email = cand.Email)
					   ,IsCurrentHired = CASE
                                          WHEN timesheet.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END
						,IsTimesheetEnable = CASE
                                                 WHEN 1 =(SELECT 1 FROM RequirementMaster RM WITH(NOLOCK) WHERE RM.RequirementID = timesheet.RequirementID AND RM.TimeSheetEntryID = 2)                     
                                                    THEN 1
                                                 ELSE 0
                                                END
						,IsActivate=ISNULL(IsActivate,0)
						,IsUsingEmail=ISNULL(IsUsingEmail,0)
						,IsUsingSMS=ISNULL(IsUsingSMS,0)
						,IsEnroll = CASE WHEN 1 = (SELECT top 1 1 From CandidatePlanTxn CPT WITH(NOLOCK) WHERE CPT.CandidateID = cand.CandidateID)
                                                    THEN 0
                                           ELSE 1
                                      END
						,ConsultantType=@ConsultantType
						,EmploymentType=@EmploymentType
						,cand.PasswordHashEncoded
						,cand.Salt
			      FROM CandidateMaster cand WITH (NOLOCK)
                          LEFT JOIN CandidatePortal cp WITH (NOLOCK) ON cp.CandidateID = cand.CandidateID
                          LEFT JOIN PortalNameMaster PNM WITH (nolock) ON Pnm.PortalNameID = CP.PortalNameID
                          LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID
                          LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = cand.CandidateID
						  LEFT JOIN CandidateTwoFactorAuthentication TwoFact WITH (NOLOCK) ON TwoFact.CandidateID = cand.CandidateID
                          LEFT JOIN Beta_vw_CurrentHiredCandidateListFinance timesheet ON timesheet.CandidateID = cand.CandidateID
                     WHERE cand.Email = @Email                          
                           AND ((@SSN IS NOT NULL
                                 AND @SSN <> ''                                 
                                 AND @SSN = RIGHT([dbo].AESDECRYPT(cand.SSN), 4))
                                OR (@SSN IS NULL
                                    OR @SSN = '')
                                AND 1 = 1)
							AND (CF.FlagID NOT IN (4,2,11,14) );   
                          -- AND (CF.FlagID NOT IN(11, 4) OR CF.FlagID IS NULL); -- Cooment By Shailesh Desai for Send Forgot Password email to Candidate
                 END;
             ELSE
                 BEGIN
                     SELECT DISTINCT
                            cand.CandidateID,
                            cand.FirstName,
                            cand.LastName,
                            cand.MiddleName,
                            cand.Email,
                            IsHired = CASE
                                          WHEN Hired.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END,
                            cp.PortalNameID,
                            PNM.PortalNameText,
                            cp.PortalID,
                            cand.SSN,

					   @EmploymentOATXNID AS EmploymentOATXNID,
					   @ContractTypeID AS ContractTypeID,
					   @ClientID AS ClientID,
					   JobAlertCount = (select COUNT(*) From JobAlertMaster where Email = cand.Email)
					   ,IsCurrentHired = CASE
                                          WHEN timesheet.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END
						,IsTimesheetEnable = CASE
                                                 WHEN 1 =(SELECT 1 FROM RequirementMaster RM WITH(NOLOCK) WHERE RM.RequirementID = timesheet.RequirementID AND RM.TimeSheetEntryID = 2)                     
                                                    THEN 1
                                                 ELSE 0
                                                END
						,IsActivate=ISNULL(IsActivate,0)
						,IsUsingEmail=ISNULL(IsUsingEmail,0)
						,IsUsingSMS=ISNULL(IsUsingSMS,0)
						,IsEnroll = CASE WHEN 1 = (SELECT top 1 1 From CandidatePlanTxn CPT WITH(NOLOCK) WHERE CPT.CandidateID = cand.CandidateID)
                                                    THEN 0
                                           ELSE 1
                                      END
						,ConsultantType=@ConsultantType
						,EmploymentType=@EmploymentType
						,cand.PasswordHashEncoded
						,cand.Salt
				 FROM CandidateMaster cand WITH (NOLOCK)
                          LEFT JOIN CandidatePortal cp WITH (NOLOCK) ON cp.CandidateID = cand.CandidateID
                          LEFT JOIN PortalNameMaster PNM WITH (nolock) ON Pnm.PortalNameID = CP.PortalNameID
                          LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID
                          LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = cand.CandidateID AND (CF.FlagID NOT IN (4,2,11,14))
						  LEFT JOIN CandidateTwoFactorAuthentication TwoFact WITH (NOLOCK) ON TwoFact.CandidateID = cand.CandidateID
						  LEFT JOIN Beta_vw_CurrentHiredCandidateListFinance timesheet ON timesheet.CandidateID = cand.CandidateID
                     WHERE cand.Email = @Email
                           AND ((@Password IS NOT NULL
                                 AND @Password <> ''
                                 AND cand.Password = @Password)
                                OR ((@Password IS NULL
                                     OR @Password = '')
                                    AND 1 = 1))
							
                           --AND (CF.FlagID NOT IN(11, 4) OR CF.FlagID IS NULL);  -- Cooment By Shailesh Desai for Send Forgot Password email to Candidate
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

