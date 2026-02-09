CREATE   PROCEDURE   [dbo].[Beta_usp_Get_Requirement_Details]              
      /*              
Author            :     Haresh Kyada              
Created ON. :     10/10/2017              
Parameter   :     exec [Beta_usp_Get_Requirement_Details]              
                        @CompanyID=1,@RequirementID =  129722              
              
Upated Date :  25-11-2019              
Update By  : Sweta Rana              
Desc: Add GP And GPM for select(change done for Bill rate calculator)              
              
--Update By : Sweta Rana - 22-12-2020              
--Added DSDID in selection              
              
------------------------------------------------------------------------------------------------------              
--SrNo.   UpdatedDate                    UpdatedBy                     Description              
--1       31-Aug-2023                             Kruti tur                     Removed extra call of 'Usp_AI_Get_RequirementAvailableSkills' on page load.              
--2       09-Feb-2024                             Shailesh Desai                Added RecruitingManager and RecruitingLead In Requirement Level CAB ID 9201              
--3       08-Mar-2024                           Shailesh Desai                Added DirectorFulfillmentID In Requirement Level CAB ID 10275              
--4       01-May-2024                             Shailesh Desai                Added RequirementCloseStatusID In Requirement Level CAB ID 10412              
--5       04-Dec-2024                             Sunil JAdhav                  Added IsTLApprovedDate In Requirement Details Level CAB ID 11032           
--6    23-APR-2025         Srishti Gaur     Added a parameter in select - Comment          
--7    25-APR-2025         Brijesh         TentativeDate RemoteOptionTypeID           
--8    07-May-2025      Aravindhan             Point of contact details added        
--9    08-may-2025      chaitali shinde     commented parameter in select -- StatusComment    
------------------------------------------------------------------------------------------------------              
*/              
@CompanyID TINYINT=0              
,@RequirementID INT = NULL              
AS              
BEGIN              
      BEGIN TRY              
            SET NOCOUNT ON              
            DECLARE @IsRequirementParsed BIT;  
  
            DECLARE @IsTLApprovedDate DATETIME =(SELECT TOP 1 CreatedDate              
                                             FROM  RequirementChangedLog WITH(NOLOCK)              
                                             WHERE RequirementID = @RequirementID              
                                                   AND OldValue = 'False'              
                                                   AND NewValue = 'True'            
               AND FieldName = 'IsTLApproved'            
                                             ORDER BY CreatedDate ASC              
                                                );          
    ----- to check that requirement is already process with JD parsing and ARTIE API  
     --DECLARE @Temp TABLE (RecordExists BIT);  
     --INSERT INTO @Temp  
     --EXEC Beta_Get_Requirement_AI_Process_Status @RequirementId = @RequirementID;  
     --SELECT @IsRequirementParsed = RecordExists FROM @Temp;  
     SET @IsRequirementParsed = 
    CASE WHEN EXISTS( SELECT 1  FROM AIDataLake.dbo.RequirementsMetaData RMETA WITH(NOLOCK) WHERE RMETA.RequirementId = @RequirementID ) 
    THEN 1 ELSE 0 END;
  
            SELECT rm.RequirementID              
                  ,rm.RequirementCode              
                  ,DueDate = CASE              
                        WHEN rm.DueDate IS NULL              
                              THEN ''              
                        ELSE CONVERT(VARCHAR(12), rm.DueDate, 101) +' '+ CONVERT(varchar(5), CONVERT(time,rm.DueDate))              
                        END              
                  ,rm.ClientJobCode              
                  ,rm.JobTitleID              
                  ,rm.JobTypeID              
                  ,rm.ClientID              
                  ,cm.ClientAccountTypeID              
                  ,rm.CategoryID  
                                    ,@IsRequirementParsed AS IsRequirementParsed  
                  ,rm.PositionsOpened              
                  ,rm.Slots              
                  ,skillAddedIDs = (SELECT STUFF( (SELECT ', '+ CAST(SA.SkillSourceID as varchar(150)) from dbo.SkillAddedTxn SA WITH(NOLOCK) WHERE SA.RequirementID = rm.RequirementID              
                                                      AND SA.NumberOfUpdates = (Select max(SA1.NumberOfUpdates) from dbo.SkillAddedTxn SA1 WITH(NOLOCK)  WHERE SA1.RequirementID = rm.RequirementID              
                                                      AND rk.SkillsAddedID is not null -- Added by Kruti              
                                                      )              
                                                                    
                                                FOR XML PATH('')),1,1,''))              
                  ,RequirementOpenDate = CASE              
                        WHEN rm.RequirementOpenDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), rm.RequirementOpenDate, 101)              
                        END              
                  ,RequirementCloseTentativeDate = CASE              
                        WHEN rm.RequirementCloseTentativeDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), rm.RequirementCloseTentativeDate, 101)              
                        END              
                  ,rm.RequirementDuration              
                  ,rm.RequirementJobDescription              
                  ,rm.ActualRequirement              
                  ,rm.IsClientUpdated              
                  ,rm.IsRequirementOpenDateASAP              
                  ,rm.SubjectLine              
                  ,jtm.JobTitleText              
                  ,cm.ClientName              
                  ,cm.IsSubmissionConfirmationRequired              
                  ,rl.RequirementLocationID              
                  ,rl.AddressID              
                  ,am.Address1              
                  ,am.Address2              
                  ,am.ZIPCodeID              
                  ,am.ZIPCode              
                  ,am.CityName              
                  ,am.StateName              
                  ,am.StateShortName              
                  ,am.CountryName              
                  ,am.CountryShortName              
                  ,AM.MainAddress              
                  ,AM.FullAddress              
                  ,rst.RequirementShiftTimingFrom              
                  ,rst.RequirementShiftTimingTo              
                  ,rst.RequirementHoursPerWeek              
                  ,InterviewStartDate = CASE              
                        WHEN rid.InterviewStartDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), rid.InterviewStartDate, 101)              
                        END              
                  ,InterviewEndDate = CASE              
                        WHEN rid.InterviewEndDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), rid.InterviewEndDate, 101)              
                        END              
                  ,rs.MandatorySkill1              
                  ,rs.MandatorySkill2              
                  ,rs.MandatorySkill3              
                  ,rs.MandatorySkill4              
                  ,rstxn.StatusID              
                  ,stxn.StatusName              
                  ,rutxn.AccountManager              
                  ,rutxn.RequirementManager              
                  ,rutxn.ResourceCoordinator              
                  ,rutxn.TeamLead              
                  ,rutxn.SDMID              
                  ,rutxn.DSDID -- Added by Sweta Rana -- 22-12-2020              
                  ,rutxn.IsTLApproved              
                  ,rutxn.IsRCApproved              
                                
                  ,ruc.RequirementUpdateClientText              
                  ,RUC.[FileName] as ClientUpdateFileName              
                  ,ucu.DisplayUserName as FileUpdateBy              
                  ,CONVERT(VARCHAR(20),ruc.CreatedDate,109) as FileUpdateDate              
              
                  ,rvisa.VisaID              
                  ,VMSManagerID = vms.ClientContactTxnID              
                  ,VMSEmail = cct.Email              
                  ,VMSManagerName = cct.ClientContactName              
                  ,VMSContactNumber = cct.ContactNumber              
                  ,mnote.RequirementMarketingNoteText              
                  ,rate.BillRateFromClient         
                  ,rate.PayRateToCandidate              
                  ,rate.MinPayRate              
                  ,rate.MaxPayRate              
                  /*,rate.PayRateToCandidate as MaxPayRate -- added by kruti*/              
                  ,rate.PayRateTypeID    
                ,payrate.PayRateTypeText  
                  ,rate.PayRateComments              
                  ,rate.BillRateFromClientCurrencyID              
                  ,rate.PayRateToCandidateCurrencyID              
                  ,RSubC.SubClientID              
                  ,CreatedDate = CASE              
                        WHEN Rdate.CreatedDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), Rdate.CreatedDate, 101)              
                        END              
                  ,ModifiedDate = CASE              
                        WHEN Rdate.ModifiedDate IS NULL              
                              THEN ''              
                        ELSE convert(VARCHAR(12), Rdate.ModifiedDate, 101)              
                        END              
                  ,DiscountPercentage = (              
                        SELECT SUM(DiscountPercentage)              
                        FROM ClientDiscount WITH (NOLOCK)              
                        WHERE ClientID = cm.ClientID              
                        )              
                  ,ContractTypeTxn = stuff((              
                              SELECT ',' + str(ContractTypeID)              
                              FROM RequirementContractTypeTxn WITH (NOLOCK)              
                              WHERE RequirementID = rm.RequirementID              
                              FOR XML path('')              
                              ), 1, 1, '')              
                  ,HiringManagerID = (SELECT TOP 1 ClientHiringManagerID              
                              FROM RequirementHiringManagerTxn WITH (NOLOCK)              
                              WHERE RequirementID = rm.RequirementID)              
                                            
                  --,PipeLinedRequirementID=CASE WHEN  pipeline.IsActive=1 THEN pipeline.PipeLinedRequirementID ELSE NULL END                                       
                  --,IsActivePipelined=pipeline.IsActive              
                  ,PipeLinedRequirementID=(SELECT TOP 1 CASE WHEN rptxn.IsActive=1 THEN rptxn.PipeLinedRequirementID ELSE NULL END              
                                                                  FROM RequirementPipelineTxn rptxn WITH(NOLOCK)              
                                                            WHERE rptxn.RequirementPipelineID =rp.RequirementPipelineID              
                                                            ORDER BY CreatedDate DESC              
                                                      )              
                  ,IsActivePipelined=(SELECT TOP 1 IsActive FROM              
                                                RequirementPipelineTxn rpt              
                                                WHERE rpt.PipeLinedRequirementID=@RequirementID              
                                                ORDER BY CreatedDate DESC              
                                                )              
              
              
                  ,RM.IsRAR              
                  ,RM.IsVetsRequirement              
                  ,BDM.BDMUserID              
                  ,RM.FLSAClassificationID              
                  ,RCD.RequirementClientCategory              
                  ,mnote.ViewID              
                  ,IsUnescortedNuclearAccess              
                  ,IsExportControlRequirement              
                  ,IsHeroBridgeRequirement              
                  ,IsRequiredCFRCompliance              
                  ,IsRemoteLocation              
                  ,rm.ClientJobTitle              
                  ,RM.IsJobPostInZipRecruiter              
                  ,RM.IsEmailToClientPartner              
                  ,RM.ReasonForDeclinationID              
                  ,RM.RequirementCloseStatusID              
                  ,DOTPosition=CASE WHEN IsDOTPosition=1 THEN 1              
                        WHEN IsDOTPosition=0 THEN 2              
                        ELSE 0 END              
                  ,CONVERT(DECIMAL(18,2), ((rate.BillRateFromClient - (rate.BillRateFromClient * (              
                        Select  CASE WHEN ISNULL((SELECT SUM(DiscountPercentage) FROM ClientDiscount WITH (NOLOCK) WHERE ClientID = cm.ClientID),0) = 0.000              
                              THEN 0.0239              
                              ELSE              
                                    (SELECT SUM(DiscountPercentage) FROM ClientDiscount WITH (NOLOCK) WHERE ClientID = cm.ClientID)              
                              END              
                        ))) - (rate.PayRateToCandidate * 1.17))) AS GP              
                  ,Convert(decimal(18,2),(((rate.BillRateFromClient - (rate.BillRateFromClient * (              
                        Select  CASE WHEN ISNULL((SELECT SUM(DiscountPercentage) FROM ClientDiscount WITH (NOLOCK) WHERE ClientID = cm.ClientID),0) = 0.000              
                              THEN 0.0239              
                              ELSE              
                                    (SELECT SUM(DiscountPercentage) FROM ClientDiscount WITH (NOLOCK) WHERE ClientID = cm.ClientID)              
                              END              
                              ))) - (rate.PayRateToCandidate * 1.17)) / CASE WHEN Convert(decimal(18,2),rate.BillRateFromClient) = 0 THEN 1 ELSE  Convert(decimal(18,2),rate.BillRateFromClient) END) * 100) AS GPM              
                  --,RequirementPipelineTxnID=pipeline.RequirementPipelineTxnID              
                  ,RRW.IsStartRemoteDueToCovid              
                  ,RICtxn.IntakeCallOrSpotlightCallNotes              
                  ,RM.DepartmentID              
                  ,RM.TimeSheetEntryID              
                  ,RM.CostCenterNumber              
                  ,Hired.OfferAcceptedCount              
                  ,ISNULL(RM.CountryID,1) AS CountryID              
                  ,RM.IsDisplayOnRangamSite -- added by Sweta rana 30 March 2023 --added new field in requirement master              
                  --,rate.Commission              
                  ,SEM.PageTitle              
                  ,SEM.PageKeywords              
                  ,SEM.PageDescription              
                  ,rk.SkillParsedID as AvailableSkillIDs -- Added By Kruti              
                  ,rutxn.RecruitingManager              
                  ,rutxn.RecruitingLead              
                  ,rutxn.DirectorFulfillmentID              
                  ,@IsTLApprovedDate AS IsTLApprovedDate           
       --,StatusComment=( SELECT TOP 1 RSCT.Comment          
       --                                     FROM RequirementStatusCommentTxn RSCT WITH(NOLOCK)          
       --                                        WHERE RSCT.RequirementID = rm.RequirementID          
       --                                        ORDER BY RSCT.CreatedDate DESC          
       --                   )          
    ,TentativeDate = CASE                
                        WHEN rm.TentativeDate IS NULL                
                              THEN ''                
                        ELSE convert(VARCHAR(12), rm.TentativeDate, 101)                
                        END           
    ,RM.RemoteOptionTypeID          
  ,POC.ClientHiringManagerID AS PointOfContactID      ,POC.ClientHiringManagerName +'(' + ISNULL(POC.Email, '') + ')' AS PointOfContactName        
            FROM RequirementMaster rm WITH (NOLOCK)              
            INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID              
            INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID              
            LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID              
            LEFT OUTER JOIN requirementskills rk WITH (NOLOCK) ON rk.RequirementID = rm.RequirementID -- Added By Kruti              
                          
            LEFT OUTER JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rst.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementInterviewDates rid WITH (NOLOCK) ON rid.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN StatusMaster stxn WITH (NOLOCK) ON rstxn.StatusID = stxn.StatusID              
            LEFT OUTER JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN UserMaster ucu WITH (NOLOCK) ON ucu.UserID= ruc.CreatedBy              
              
            LEFT OUTER JOIN RequirementVisa rvisa WITH (NOLOCK) ON rvisa.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN ClientContactTxn cct WITH (NOLOCK) ON cct.ClientContactTxnID = vms.ClientContactTxnID              
            LEFT OUTER JOIN RequirementMarketingNote mnote WITH (NOLOCK) ON mnote.RequirementID = rm.RequirementID and mnote.CompanyID=@CompanyID              
            LEFT OUTER JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID    
        LEFT OUTER JOIN PayRateTypeMaster payrate WITH (NOLOCK) ON payrate.PayRateTypeID = rate.PayRateTypeID  
            LEFT OUTER JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = rm.RequirementID              
            LEFT OUTER JOIN RequirementSubClientTxn RSubC WITH (NOLOCK) ON RSubC.RequirementID = rm.RequirementID              
            --For Actual Requirment              
            LEFT OUTER JOIN RequirementPipeline rp WITH(NOLOCK) ON rp.ActualRequirementID=rm.RequirementID              
            LEFT OUTER JOIN RequirementBusinessDevelopmentManagerUserTxn BDM with(nolock) on bdm.RequirementID=rm.RequirementID              
            LEFT OUTER JOIN RequirementCategoryDetail RCD WITH(NOLOCK) ON RCD.RequirementID=RM.RequirementID              
            LEFT OUTER JOIN RequirementRemoteWork RRW WITH(NOLOCK) ON RRW.RequirementID=RM.RequirementID              
            LEFT OUTER JOIN SEOConfigurationMaster SEM WITH(NOLOCK) ON SEM.RequirementID = RM.RequirementID --added by kruti for seo configuration              
            LEFT JOIN RequirementIntakeCallTxn RICtxn WITH(NOLOCK) ON RICtxn.RequirementID=RM.RequirementID            
      LEFT OUTER JOIN (SELECT IPOC.RequirementID, IPOC.ClientHiringManagerID,ICHM.ClientHiringManagerName,ICHM.Email FROM RequirementPointOfContatTxn IPOC WITH (NOLOCK)        
   INNER JOIN ClientHiringManagerMaster ICHM WITH (NOLOCK) ON IPOC.ClientHiringManagerID = ICHM.ClientHiringManagerID) POC      ON POC.RequirementID = RM.RequirementID          
            LEFT JOIN (              
            SELECT S.RequirementID,Count(MS.MultipleSelectionID) as OfferAcceptedCount from Selection S WITH(NOLOCK)              
                  INNER JOIN MultipleSelection MS WITH(NOLOCK)              
                        ON MS.SelectionID=S.SelectionID              
                  INNER JOIN OfferAcceptedTXN oat WITH(NOLOCK)              
                        ON oat.MultipleSelectionID=MS.MultipleSelectionID              
                  WHERE S.RequirementID=@RequirementID              
                  Group by S.RequirementID              
            ) Hired on Hired.RequirementID=RM.RequirementID              
            WHERE RM.CompanyID=@CompanyID              
                  AND rm.RequirementID = @RequirementID              
                          
            EXEC Beta_usp_GetAll_Requirement_ShiftTimings @CompanyID,@RequirementID              
              
            EXEC [Beta_Usp_Get_RequirementSelectedSkills] @RequirementID --added by kruti              
              
            --EXEC [Usp_AI_Get_RequirementAvailableSkills] @RequirementID              
              
      END TRY              
              
      BEGIN CATCH              
            EXEC uspErrorHandling              
      END CATCH;              
END

GO

