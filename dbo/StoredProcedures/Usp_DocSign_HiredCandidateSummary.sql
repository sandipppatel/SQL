CREATE PROCEDURE [Usp_DocSign_HiredCandidateSummary]
	
/*
Author		: Sandip Patel
Created On	: 04/03/2019
Description	: Usp_Onboarding_OfferAcceptedCandidates...............
Parameters	:
			EXEC  [dbo].[Usp_DocSign_HiredCandidateSummary]
				@CandidateID=504318
*/
--DECLARE
@CandidateID INT = 0
,@CompanyID INT  = 1
,@IsInBoarding Bit = 0 
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ActionID INT= 7;
             SELECT RM.RequirementID,
                    RM.RequirementCode,
                    JTM.JobTitleText,
                    CONCAT(vAm.CityName, ' ', vAM.StateShortName, ', ', vAM.ZIPCode) AS [JobLocation],
                    RM.RequirementOpenDate,
                    RM.RequirementCloseTentativeDate,
                    RM.RequirementDuration,
                    CLM.ClientName,
                    CLM.ClientID,
                    HSM.HiringStatusText			,

                    --,S.CandidateID
                    --,S.SelectionID
                    --,isnull(CCT.ClientContactName,'--')as ContactName
                    MS.ActionTakenDate			 ,
                    --,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection	ms WITH (NOLOCK)
                    --		inner join UserMaster UM WITH (NOLOCK) on ms.UserID=um.UserID --um.RoleID=8 and 
                    --			where SelectionID= s.SelectionID and ms.ActionTaken=3) 
                    -- ,TeamLeadEmail=(Select top 1 FEM.Email from MultipleSelection	ms WITH (NOLOCK)
                    --		inner join FromEmailMaster FEM WITH (NOLOCK) on FEM.UserID  = MS.UserID
                    --			where SelectionID= s.SelectionID and ms.ActionTaken=3) 
                    X.DisplayUserName AS TeamLeadName,
                    X.Email AS TeamLeadEmail,
                    X.WorkPhone AS Phone,
                    X.Extension,
				X.SelectionID,
				StartDate = CASE WHEN EmploymentStartDate IS NULL
								 THEN OAM.OfferAcceptedStartDate
								 ELSE E.EmploymentStartDate
							END,

			 
				EndDate = CASE WHEN EE.EmploymentExpectedEndDate IS NULL
							THEN OAM.OfferAcceptedEndDate
							ELSE
							EE.EmploymentExpectedEndDate
						  END
             --,COUNT(S.SelectionID) OVER() TotalCount		
             --,OAM.OfferAcceptedID
             --,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID)
             --,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=S.CandidateID) as IsSMS 
             --,PayRateToCandidate=nullif(convert(varchar,OAM.PayRateToCandidate) + '/','')+ PT.PayRateTypeText 
             --,BillRateFromClient=nullif(convert(varchar,OAM.BillRateFromClient) + '/','')+ PT.PayRateTypeText 
             --,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
             --				left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
             --			where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
             --			)--Confirmed for this requirement		 
             --,CLM.ClientAccountTypeID
             --,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
             FROM Selection S WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.MultipleSelectionID = MS.MultipleSelectionID
				  INNER JOIN EmploymentOfferAcceptedTXN ED WITH (NOLOCK) ON ED.OfferAcceptedTXNID = OTXN.OfferAcceptedTXNID
				  LEFT JOIN  Employment E  WITH (NOLOCK) ON E.EmploymentOATXNID = ED.EmploymentOATXNID
				  LEFT JOIN  EmploymentEnd EE  WITH (NOLOCK) ON EE.EmploymentOATXNID = E.EmploymentOATXNID

                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  LEFT JOIN
             (
                 SELECT MS.SelectionID,
                        MS.UserID,
                        UM.DisplayUserName,
                        UM.WorkPhone,
                        UM.Extension,
                        FEM.Email,
                        ms.ActionTaken 
                 FROM MultipleSelection ms WITH (NOLOCK)
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID
                      INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.UserID = MS.UserID
				  INNER JOIN ClientAccountType CAT WITH(NOLOCK) ON CAT.ClientAccountTypeID  = FEM.ClientAccountTypeID
                 WHERE ms.ActionTaken = 3
			  AND FEM.IsActive = 1
			  AND CAT.CompanyID = @CompanyID
             ) X ON X.SelectionID = S.SelectionID
                  LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                  LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
                  LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
                  LEFT JOIN vw_AddressDetail vAM WITH (NOLOCK) ON RL.AddressID = vAm.AddressID
             WHERE SS.ActionID = @ActionID
                   AND MS.ActionTaken = @ActionID
                   AND S.CandidateID = @CandidateID
			    AND ((@IsInBoarding = 0 and HSM.HiringStatusID IN (1,2,3))
				    OR
				    (@IsInBoarding = 1 and HSM.HiringStatusID = 1))
             ORDER BY S.SelectionID ASC;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

