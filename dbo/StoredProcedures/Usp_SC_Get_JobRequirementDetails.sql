

  
CREATE PROCEDURE [Usp_SC_Get_JobRequirementDetails]  
-- =============================================  
--sp_helptext 'Usp_SC_Get_JobRequirementDetails'  
  
--exec Usp_SC_Get_JobRequirementDetails 47430,5  
  
-- Author:  Vishakha Thorave  
-- Create date: 6 June 2022  
-- Description: Get Job Requirements  
-- EXEC Usp_SC_Get_JobRequirementDetails 48444,5,3  
  
-- Revised History:  
--  Name : Sunil Patel  
-- Date : 20th Oct 2022  
-- DESC :Added CountryShortName and BaseAddress  
  
-- Revised History:  
--  Name : Aravindhan  
-- Date : 28th Apr 2023  
-- DESC : Un-commented the query to select mapping client  
  
-- update by Aravindhan on 01-May-2023 - Added Time Zone short name in shift timinings  
-- =============================================  
-- Add the parameters for the stored procedure here  
@RequirementID INT = 0,  
@ClientID INT = 0,  
@TalentChannelID INT = 3  
,@CandidateID INT=0  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY    
     --SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID = @ClientID  
  
     SELECT rm.RequirementID  
      ,rm.PositionsOpened  
      ,rm.Slots  
      ,rm.CreatedDate        
                     ,(SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(@ClientID,@RequirementID)) RequirementCode  
      --,CONVERT(VARCHAR,rm.RequirementOpenDate,105) as RequirementOpenDate  
      --,CONVERT(VARCHAR,rm.RequirementCloseTentativeDate,105) as RequirementCloseTentativeDate  
      --,CONVERT(VARCHAR,rm.DueDate,105) as DueDate  
      ,rm.RequirementOpenDate  
      ,rm.RequirementCloseTentativeDate      
      ,rm.DueDate  
      ,DATEDIFF(day,rm.CreatedDate , GetDate()) as NoOfDays   
      ,rm.RequirementDuration  
      ,rm.RequirementJobDescription  
      ,convert(varchar, rm.CreatedDate ,107) as CreatedDate  
      ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.CreatedDate, 100), 7)) Createdtime  
      ,CreatedBy=CreateUser.DisplayUserName  
      ,ModifiedBy=ModifiedUser.DisplayUserName  
      ,convert(varchar, rm.ModifiedDate ,107) as ModifiedDate  
      ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.ModifiedDate, 100), 7)) Modifiedtime  
      ,JT.JobTitleText  
      ,ISNULL(AM.Address1,vw_Add.BaseAddress) as Location   
      ,JTM.JobTypeText  
      ,'SourcePros' Source  
      ,RR.BillRateFromClient  
      ,PRT.PayRateTypeText  
     ,LAI=CONVERT(int,RI.TAI)  
     ,PAI=CONVERT(int,RI.AAI)  
      ,Jpt.JobCollectionID as CollectionID   
      ,Experience  
      ,ROT.Description RemoteOptionType  
      ,SM.StatusName,  
      ZM.ZIPCode,  
      CITYM.CityName,  
      STM.StateName,  
      STM.StateShortName,  
      JobcollectionID =  ISNULL(RPT.JobcollectionID, 0),   
      RM.ClientID,  
      CM.ClientName,  
      RQS.Skills,  
      vw_Add.CountryShortName,   
      vw_Add.BaseAddress,  
      DM.DepartmentName,  
      CASE    
                      WHEN A.actionId in (5) THEN 'Interview'    
          WHEN A.actionId in (8) THEN 'Not Selected'    
          WHEN A.actionId in (1,2) THEN 'Applied'   
          WHEN A.actionId in (6,7) THEN 'Hired'    
          WHEN A.actionId in (3,4) THEN 'In Review'    
                      ELSE 'NA'    
                      END ApplicationStatus,  
     CONVERT(VARCHAR, RI.ScoreDate ,107) AS ScoreDate,  
      CONVERT(VARCHAR, SR.StartDateUtc ,107) AS EAIScoreDate,  
     COALESCE ((select TOP 1 JobActivityDate from CandidateRequirementActivityTxn WITH(NOLOCK)  
                    where RequirementID =@RequirementID and JobActivityTypeID = 4 AND CandidateID=@CandidateID ),null) LastViewdDate,  
      COALESCE((SELECT COUNT(1)ScannedEditCount FROM ScannedViewJob SVJ WITH(NOLOCK)  
                            WHERE JobcollectionID  =Jpt.JobcollectionID  
                            GROUP BY JobCollectionID),0) ScannedEditCount,  
      COALESCE((SELECT COUNT(1) ScannedCreditCount FROM ScannedViewJob SVJ WITH(NOLOCK)  
          WHERE ModifyClick = 0 and JobcollectionID = JCS.JobCollectionID  
          GROUP BY JobCollectionID),0) ScannedCreditCount   
      from RequirementMaster rm WITH(NOLOCK)  
      left join Selection S with (nolock)  
                on RM.RequirementID = s.RequirementID  
            left join SingleSelection ss with (nolock)   
                on SS.SelectionID = s.SelectionID  
            left join ActionMaster A with (nolock)   
                on A.ActionID = SS.ActionID  
      left join JobTitleMaster JT WITH (NOLOCK)    
      on JT.JobTitleID = rm.JobTitleID  
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK)    
         ON DM.DepartmentID = rm.DepartmentID   
      left join RequirementSkill RQS WITH (NOLOCK)    
         on RQS.RequirementID = rm.RequirementID  
      left join RequirementLocation RL WITH (NOLOCK)    
      on RL.RequirementID = rm.RequirementID  
      left join AddressMaster AM WITH (NOLOCK)    
      on RL.AddressID = AM.AddressID  
     LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
      ON vw_add.AddressID=AM.AddressID  
      LEFT OUTER JOIN ZIPCodeMaster AS ZM   
      ON AM.ZIPCodeID = ZM.ZIPCodeID  
      LEFT OUTER JOIN dbo.CityMaster AS CITYM   
         ON CITYM.CityID = ZM.CityID   
      LEFT OUTER JOIN dbo.StateMaster AS STM   
         ON STM.StateID = CITYM.StateID  
      left join JobTypeMaster JTM WITH (NOLOCK)   
      on JTM.JobTypeID = rm.JobTypeID  
      left join RequirementRate RR WITH (NOLOCK)   
      on RR.RequirementID = rm.RequirementID  
      left join PayRateTypeMaster PRT WITH (NOLOCK)   
      on PRT.PayRateTypeID = RR.PayRateTypeID  
      left join RemoteOptionTypeMaster ROT WITH (NOLOCK)    
      on ROT.RemoteOptionTypeID = rm.RemoteOptionTypeID   
      left Join RequirementIndicator RI WITH (NOLOCK)   
      on RI.RequirementID = rm.RequirementID    
      left join RequirementStatusTxn RS WITH (NOLOCK)   
      on RS.RequirementID =rm.RequirementID  
      Left join JobPostTxn Jpt WITH (NOLOCK)   
      on Jpt.RequirementID =rm.RequirementID  
      and Jpt.TalentChannelID =@TalentChannelID       
      LEFT OUTER JOIN RequirementProcessTxn RPT WITH (NOLOCK)   
      ON RPT.RequirementID = RM.RequirementID   
      left Join JobCollectionScore JCS WITH (NOLOCK)   
      on JCS.JobCollectionID =RPT.JobcollectionID  
      left join JobCollectionSurveyTxn JS WITH (NOLOCK)   
      on JS.JobCollectionID =JPT.JobcollectionID  
     left join SurveyResponse SR WITH (NOLOCK)   
      on SR.SurveyResponseId =JS.SurveyResponseID  
      left join StatusMaster SM WITH (NOLOCK)   
      on SM.StatusID =Rs.StatusID  
      LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)   
      ON CM.ClientID = RM.ClientID   
       
     LEFT JOIN UserMaster CreateUser WITH(NOLOCK)  
      ON CreateUser.UserID=RM.CreatedBy  
     LEFT JOIN UserMaster ModifiedUser WITH(NOLOCK)  
      ON ModifiedUser.UserID=RM.ModifiedBy  
      where rm.RequirementID =@RequirementID   
      And rm.ClientID =@ClientID    
  
     SELECT   
        rm.RequirementID  
        ,rst.RequirementShiftTimingID  
        ,COALESCE(rst.RequirementShiftTimingFrom,'N/A') RequirementShiftTimingFrom  
        ,COALESCE(rst.RequirementShiftTimingTo,'N/A') RequirementShiftTimingTo  
        ,COALESCE(rst.RequirementHoursPerWeek,0) RequirementHoursPerWeek  
        ,TZ.ShortName TimeZoneCode  
      from   
         RequirementMaster rm WITH (NOLOCK)  
         inner join RequirementShiftTimings rst WITH (NOLOCK)  
         on rm.RequirementID =rst.RequirementID  
       LEFT JOIN TimeZone TZ WITH (NOLOCK)  
      ON TZ.ID = rst.FirstTimeZoneId  
            where rm.RequirementID = @RequirementID    
            And rm.ClientID = CASE WHEN @ClientID=0 THEN rm.ClientID ELSE @ClientID END   
           
     SELECT rm.RequirementID  
       ,RCU.FileDocument  
       ,RCU.FileType  
       ,RCU.FileExtension  
       ,RCU.FileName  
      from RequirementMaster rm WITH (NOLOCK)  
      inner join RequirementUpdateClient RCU WITH (NOLOCK)  
      on RCU.RequirementID = rm.RequirementID  
      where  
        rm.RequirementID = @RequirementID  
        And rm.ClientID =@ClientID   
        and RCU.FileDocument IS NOT NULL     
  
     SELECT  
        rm.RequirementID          
       ,RD.FileName   
       ,RD.FileType   
       ,RD.FileExtension   
      from   
           RequirementMaster rm WITH (NOLOCK)  
           inner join RequirementDocument RD WITH (NOLOCK)  
            on RD.RequirementID = rm.RequirementID  
      where   
           rm.RequirementID = @RequirementID      
           And rm.ClientID =@ClientID   
  
     SELECT  
       COALESCE(COUNT(CASE WHEN SS.ActionID= 3 AND SM.SubmissionStatus = 2 THEN SS.ActionID  END),0) AS 'Submission'  
       ,COALESCE(COUNT(CASE WHEN SS.ActionID  = 3 AND SM.SubmissionStatus = 1 THEN SS.ActionID  END),0) AS 'ReadyToSubmit'  
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 4 THEN SS.ActionID  END),0) AS 'Shortlisted'   
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 5 THEN SS.ActionID  END),0) AS 'Interview'  
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 6 THEN SS.ActionID  END),0) AS 'Offered'  
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 7 THEN SS.ActionID  END),0) AS 'Accepted'  
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 9 THEN SS.ActionID  END),0) AS 'Rejected'  
       ,PotentialMatches = ISNULL((SELECT COUNT(CD.CandidateID) FROM ResumeMatch RSM WITH (NOLOCK)  
        INNER JOIN CandidateMaster CD WITH (NOLOCK)   
         ON RSM.CandidateID =CD.CandidateID  
         WHERE RSM.RequirementID = @RequirementID),0)  
       ,QualifiedSubmissions = ISNULL((SELECT SUM(TotalSubmission)  
        FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)  
        WHERE TSubmission.RequirementID = @RequirementID), 0)  
      FROM requirementMAster RM  WITH (NOLOCK)  
      LEFT JOIN Selection S WITH (NOLOCK)  
       ON RM.RequirementID = S.RequirementID  
      LEFT JOIN SingleSelection SS WITH (NOLOCK)  
       ON SS.SelectionID=s.SelectionID  
      LEFT JOIN MultipleSelection MSub WITH (NOLOCK)  
       ON MSub.SelectionID = SS.SelectionID AND MSub.ActionTaken=3  
      LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)  
       ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID  
      LEFT JOIN SubmissionMaster SM WITH (NOLOCK)  
       ON SM.SubmissionID = sTxn.SubmissionID  
      WHERE RM.RequirementID = @RequirementID   
      AND rm.ClientID =@ClientID    
      GROUP BY rm.RequirementID  
                                
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END

GO

