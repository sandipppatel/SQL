CREATE PROCEDURE[dbo].[Usp_LinkedServer_SC_SupportProvider_Get_JobDetails]          
-- =============================================         
/*         
Author  : Shilpa Kulkarni        
Create date : 04 sept  2024        
Description  : Get job details         
Parameter  : EXEC Usp_SC_SupportProvider_Get_JobDetails     
*/         
-- =============================================         
@RequirementID INT = 0,         
@UserID INT=0,         
@SupportProviderID INT=0,    
@TalentChannelID INT=0    
    
AS         
    BEGIN         
        BEGIN TRY         
            SET NOCOUNT ON;         
          
                SELECT rm.RequirementID,         
                    rm.RequirementCode,         
                    DueDate = CASE         
                                  WHEN rm.DueDate IS NULL         
                                  THEN NULL         
                                  ELSE CONVERT(VARCHAR(10), rm.DueDate, 126)         
                              END,         
                    TentativeDate= CASE         
                                        WHEN rm.TentativeDate IS NULL         
                                        THEN NULL         
                                        ELSE CONVERT(VARCHAR(10), rm.TentativeDate, 126)         
                                    END,         
                    rm.ClientJobCode,         
                    rm.JobTitleID,         
                    rm.JobTypeID,         
                    rm.ClientID,         
                    rm.CategoryID,         
                    rm.PositionsOpened,         
                    rm.Slots,         
                    RequirementOpenDate = CASE         
                                              WHEN rm.RequirementOpenDate IS NULL         
                                              THEN NULL         
                                              ELSE CONVERT(           VARCHAR(10), rm.RequirementOpenDate, 126)         
                                          END,         
                    RequirementCloseTentativeDate = CASE         
                                                        WHEN rm.RequirementCloseTentativeDate IS NULL         
                                                        THEN NULL         
                                                        ELSE CONVERT( VARCHAR(10), rm.RequirementCloseTentativeDate, 126)         
                                                    END,         
                  ISNULL(RM.RequirementDuration, '0')         
                    AS RequirementDuration,         
                    rm.RequirementJobDescription,         
                    rm.IsClientUpdated,         
                    rm.IsRequirementOpenDateASAP,         
                    jtm.JobTitleText,         
                    cm.ClientName,         
                    rl.RequirementLocationID,         
                    rl.AddressID,         
                    REQADD.Address1,         
                    REQADD.Address2,         
                    REQADD.ZIPCodeID,         
     REQADD.CountryID,         
                    REQADD.ZIPCode,         
                    REQADD.CityName,         
                    REQADD.StateName,         
                    REQADD.StateShortName,         
                    REQADD.CountryName,         
                    REQADD.CountryShortName,         
     REQADD.BaseAddress as Location,         
     JPX.JobcollectionID JobCollectionID,         
                    rstxn.StatusID,         
                    stxn.StatusName,         
     AccountManager=userAM.DisplayUserName,         
     AccountManagerEmail=userAM.UserEmail,         
     AccountManagerPhone=userAM.WorkPhone,         
     AccountManagerEntension=userAM.Extension,         
                    ruc.RequirementUpdateClientText,         
                    rvisa.VisaID,         
                    rate.BillRateFromClient,         
                    rate.PayRateToCandidate,         
                    rate.PayRateTypeID,         
     PTM.PayRateTypeText,         
                    RM.IsRAR,         
                    CreatedUser = RM.CreatedBy,         
                    ModifiedUser = RM.ModifiedBy,         
                    ruc.RequirementUpdateClientText, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12         
                    RUC.[FileName] AS ClientUpdateFileName, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12         
                    ucu.DisplayUserName AS FileUpdateBy, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12         
     rm.DepartmentID,         
     rm.JobTypeTimeMasterId,         
     rm.CostCenterNumber,         
     rm.RemoteOptionTypeID,         
     rate.BillRateFromClientCurrencyID,         
     ISNULL(cumBill.Code , 'USD') AS BillRateFromClientCurrencyCode         
       ,rate.PayRateToCandidateCurrencyID         
       ,ISNULL(cumBill.Code,'USD') AS PayRateToCandidateCurrencyCode         
     ,rm.Experience,              
     rs.Skills,         
              
     SavedJob.UserRequirementActivityTxnID,         
     LMS.TalentChannelId         
     ,RM.CreatedDate         
     ,DM.DepartmentName         
     ,remoteM.DisplayCaption as RemoteOptionType         
     ,JobTM.JobTypeText         
     ,CandidateApplied=Applied.CandidateApplied         
     ,JobActivityDate=FORMAT(ViewJob.JobActivityDate, 'MMM dd, yyyy')         
     ,ViewJob.UserRequirementActivityTxnID as ViewJobTxnID          
     ,ClientReferralTxn.ReferralClientID         
             FROM RequirementMaster rm WITH (NOLOCK)         
                INNER JOIN JobTitleMaster jtm WITH (NOLOCK)          
     ON jtm.JobTitleID = rm.JobTitleID         
                INNER JOIN ClientMaster cm WITH (NOLOCK)          
     ON cm.ClientID = rm.ClientID         
    LEFT JOIN DepartmentMaster DM WITH(NOLOCK)         
     ON DM.DepartmentID=RM.DepartmentID         
    LEFT JOIN RemoteOptionTypeMAster remoteM WITH(NOLOCK)         
     ON remoteM.RemoteOptionTypeID=RM.RemoteOptionTypeID         
    LEFT JOIN JobTypeMAster JobTM WITH(NOLOCK)         
     ON JobTM.JobTypeID=RM.JobTypeID         
         
         
                LEFT JOIN RequirementLocation RL WITH(NOLOCK)         
     ON RM.RequirementID=RL.RequirementID         
    LEFT JOIN vw_SC_AddressDetail REQADD WITH(NOLOCK)         
     ON REQADD.AddressID=RL.AddressID         
                LEFT JOIN CountryMaster cttm WITH (NOLOCK)          
     ON REQADD.CountryID = cttm.CountryID         
                LEFT JOIN RequirementSkill rs WITH (NOLOCK)          
     ON rs.RequirementID = rm.RequirementID         
                LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK)          
     ON rstxn.RequirementID = rm.RequirementID         
                LEFT JOIN StatusMaster stxn WITH (NOLOCK)          
     ON rstxn.StatusID = stxn.StatusID         
                LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK)          
     ON rutxn.RequirementID = rm.RequirementID         
     LEFT OUTER JOIN UserMaster userAM WITH (NOLOCK)          
     ON userAM.UserID = 3   
                LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK)          
     ON ruc.RequirementID = rm.RequirementID         
                LEFT OUTER JOIN UserMaster ucu WITH (NOLOCK)          
     ON ucu.UserID = ruc.CreatedBy         
                LEFT JOIN RequirementVisa rvisa WITH (NOLOCK)          
     ON rvisa.RequirementID = rm.RequirementID         
                LEFT JOIN RequirementRate rate WITH (NOLOCK)          
     ON rate.RequirementID = rm.RequirementID         
    LEFT JOIN PayrateTypeMaster PTM WITH(NOLOCK)         
     ON PTM.PayRateTypeID=Rate.PayRateTypeID         
                LEFT JOIN JobTypeMaster JTYM WITH(NOLOCK)          
     ON rm.JobTypeID = JTYM.JobTypeID         
    LEFT JOIN RequirementComment RC WITH(NOLOCK)          
     ON  RC.RequirementID = rm.RequirementID       
 LEFT JOIN LinkedServermaster LMS WITH(NOLOCK)          
     ON  LMS.CompanyID = rm.CompanyID       
    LEFT JOIN JobPostTxn JPX WITH(NOLOCK)          
     ON  JPX.RequirementID = rm.RequirementID         
    LEFT JOIN CurrencyMaster cumBill WITH(NOLOCK)          
     ON cumBill.CurrencyID = rate.BillRateFromClientCurrencyID         
    LEFT JOIN CurrencyMaster cumPay WITH(NOLOCK)          
     ON cumPay.CurrencyID = rate.PayRateToCandidateCurrencyID         
    LEFT JOIN (SELECT MAX(UserRequirementActivityTxnID) as UserRequirementActivityTxnID,RequirementID          
     FROM UserRequirementActivityTxn act WITH(NOLOCK)         
     WHERE UserID=@UserID AND JobActivityTypeID=2 --Saved Job         
      AND act.RequirementID=@RequirementID         
     GROUP BY RequirementID)  SavedJob          
      ON SavedJob.RequirementID=RM.RequirementID          
         
    LEFT JOIN (SELECT MAX(UserRequirementActivityTxnID) as UserRequirementActivityTxnID,RequirementID,MAX(JobActivityDate) as JobActivityDate          
     FROM UserRequirementActivityTxn act WITH(NOLOCK)         
     WHERE UserID=@UserID AND JobActivityTypeID=4 --View Job         
      AND act.RequirementID=@RequirementID         
     GROUP BY RequirementID)  ViewJob          
      ON ViewJob.RequirementID=RM.RequirementID          
             
    LEFT JOIN (SELECT S.RequirementID,COUNT(S.CandidateID) AS CandidateApplied FROM Selection S WITH(NOLOCK)         
     INNER JOIN CandidateMaster CM WITH(NOLOCK)         
      ON CM.CandidateID=S.CandidateID          
     INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)         
      ON CCM.CandidateID=S.CandidateID         
     WHERE CCM.SupportProviderID=@SupportProviderID AND CCM.IsActive=1 -- Connected with Support Provider         
     Group By S.RequirementID         
     ) Applied ON Applied.RequirementID=RM.RequirementID         
    LEFT JOIN (         
     SELECT  MAX(ClientID) as ReferralClientID          
      FROM ClientReferralTxn CRT WITH(NOLOCK)         
      INNER JOIN ClientReferralStatusTxn CRST WITH(NOLOCK)         
       ON CRT.ClientReferralTxnId=CRST.ClientReferralTxnId         
      WHERE CRT.ReferredByCompanyID=@SupportProviderID         
      AND CRT.IsActive=1 -- associate employer status active         
      AND CRST.AssociatedEmployerStatusMasterID=1--Approved         
      GROUP BY ClientID         
    )ClientReferralTxn ON ClientReferralTxn.ReferralClientID=RM.ClientID         
             WHERE rm.RequirementID=@RequirementID         
         
    EXEC Usp_SC_Get_JobRequirementShifts @RequirementID;         
      END TRY         
        BEGIN CATCH         
            EXEC uspErrorHandling;         
        END CATCH;         
    END;

GO

