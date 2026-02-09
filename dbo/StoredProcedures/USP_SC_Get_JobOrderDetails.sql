
CREATE PROCEDURE [USP_SC_Get_JobOrderDetails]  
-- =============================================  
-- Author:  Sunil Patel  
-- Create date: 11th April 2022  
-- Description: Get Job Details  
-- EXEC USP_SC_Get_JobOrderDetails 47338  
-- =============================================  
-- Add the parameters for the stored procedure here  
@RequirementID INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             SELECT rm.RequirementID,  
     rm.RequirementCode,  
     (SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(rm.ClientID,@RequirementID)) AS  RequirementCode_Display,                      
     -- CAST(ISNULL(RPT.IsSearchPriority, 0) AS BIT) AS IsPriority,       
                    DueDate = CASE  
                                  WHEN rm.DueDate IS NULL  
                                  THEN ''  
                                  ELSE CONVERT(                       VARCHAR(10), rm.DueDate, 126)  
                              END,  
                    TentativeDate = CASE  
                                        WHEN rm.TentativeDate IS NULL  
                                        THEN ''  
                                        ELSE CONVERT(                 VARCHAR(10), rm.TentativeDate, 126)  
                                    END,  
                    rm.ClientJobCode,  
                    rm.JobTitleID,  
                    rm.JobTypeID,  
                    rm.ClientID,                      
                    rm.CategoryID,  
                    rm.PositionsOpened,                      
                    RequirementOpenDate = CASE  
                                              WHEN rm.RequirementOpenDate IS NULL  
                                              THEN ''  
                                              ELSE CONVERT(           VARCHAR(10), rm.RequirementOpenDate, 126)  
                                          END,  
                    RequirementCloseTentativeDate = CASE  
                                                        WHEN rm.RequirementCloseTentativeDate IS NULL  
                                                        THEN ''  
                                                        ELSE CONVERT( VARCHAR(10), rm.RequirementCloseTentativeDate, 126)  
                                                    END,  
                   
                        ISNULL(RM.RequirementDuration, '0')  
                     AS RequirementDuration,  
                    rm.RequirementJobDescription,  
                    --rm.ActualRequirement,  
                    rm.IsClientUpdated,  
                    rm.IsRequirementOpenDateASAP,  
                    --rm.SubjectLine,  
                    jtm.JobTitleText,  
                    rl.RequirementLocationID,  
                    rl.AddressID,  
                    am.Address1,  
                    am.Address2,  
                    am.ZIPCodeID,  
     stm.CountryID,  
                    zm.ZIPCode,  
                    --zm.Latitude,  
                    --zm.Longitude,  
                    ctm.CityName,  
                    stm.StateName,  
                    stm.StateShortName,  
                    cttm.CountryName,  
                    cttm.CountryShortName,   
     JPX.JobcollectionID JobCollectionID,                    
                    rstxn.StatusID,             
                    stxn.StatusName,        
     rutxn.AccountManager,              
                    ruc.RequirementUpdateClientText,  
                    rvisa.VisaID,                    
                    rate.BillRateFromClient,  
                    rate.PayRateToCandidate,  
                    rate.PayRateTypeID,                     
                    RM.IsRAR,                 
                    coalesce(ctm.CityName+', ', '')+COALESCE(stm.StateShortName+' ', '')+ISNULL(zm.ZIPCode, '') AS RequirementAddress,  
                    CreatedUser = RM.CreatedBy,  
                    ModifiedUser = RM.ModifiedBy,  
                    ruc.RequirementUpdateClientText, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12  
                    RUC.[FileName] AS ClientUpdateFileName, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12  
                    ucu.DisplayUserName AS FileUpdateBy, --https://network.sourceabled.com/Feedback/EditByAnotherUser?feedbackId=12  
            
    rm.DepartmentID,  
    rm.JobTypeTimeMasterId,  
    --rm.TimeSheetEntryID,  
    rm.CostCenterNumber,  
    --rm.IsNationwide,  
    --rm.RecurringFrequency,  
    rm.RemoteOptionTypeID,  
    rate.BillRateFromClientCurrencyID  
,(SELECT  
   ISNULL((SELECT TOP 1  
     cum.Code  
    FROM CurrencyMaster cum  
    WHERE cum.CurrencyID = rate.BillRateFromClientCurrencyID)  
   , 'USD'))  
 AS BillRateFromClientCurrencyCode  
   ,rate.PayRateToCandidateCurrencyID  
   ,(SELECT  
   ISNULL((SELECT TOP 1  
     cum.Code  
    FROM CurrencyMaster cum  
    WHERE cum.CurrencyID = rate.PayRateToCandidateCurrencyID)  
   , 'USD')) AS PayRateToCandidateCurrencyCode,  
   isnull(RC.Comment,'') Comment,  
   rm.Experience,  
   RCT.ContractTypeID,  
   rs.Skills as SkillSet  
     
             FROM RequirementMaster rm WITH (NOLOCK)  
                  INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID  
                  LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID  
                  LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID  
                  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID  
                  LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID  
                  LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID  
                  LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID  
                  LEFT JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID  
                  LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID  
                  LEFT JOIN StatusMaster stxn WITH (NOLOCK) ON rstxn.StatusID = stxn.StatusID      
      LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID                
                  LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID  
                  LEFT OUTER JOIN UserMaster ucu WITH (NOLOCK) ON ucu.UserID = ruc.CreatedBy  
                  LEFT JOIN RequirementVisa rvisa WITH (NOLOCK) ON rvisa.RequirementID = rm.RequirementID               
                  LEFT JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID                 
      LEFT JOIN JobTypeMaster JTYM WITH(NOLOCK) ON rm.JobTypeID = JTYM.JobTypeID  
      LEFT JOIN RequirementComment RC WITH(NOLOCK) ON  RC.RequirementID = rm.RequirementID  
      LEFT JOIN RequirementContractTypeTxn RCT WITH(NOLOCK) ON  RCT.RequirementID = rm.RequirementID  
      LEFT JOIN JobPostTxn JPX WITH(NOLOCK) ON  JPX.RequirementID = rm.RequirementID  
                                                          and JPX.TalentChannelID = 3      
             WHERE rm.RequirementID = @RequirementID;  
  
     EXEC Usp_SC_Get_JobRequirementShifts @RequirementID;  
  
     EXEC usp_SC_Get_RequirementDocument @RequirementID;  
             
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

