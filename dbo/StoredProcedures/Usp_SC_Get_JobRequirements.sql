
CREATE PROCEDURE [Usp_SC_Get_JobRequirements]    
-- =============================================    
-- Author:  Vishakha Thorave    
-- Create date: 18 April 2022    
-- Description: Get Job Requirements    
-- EXEC Usp_SC_Get_JobRequirements 47340,190,3    
-- Updated : Suchit Khunt    
    
-- Revised History:    
--  Name : Vishakha thorave    
-- Date : 05/02/2022    
-- DESC :To get EAI score added one column    
    
--  Name : Vishakha thorave    
-- Date : 05/03/2022    
-- DESC : Removed the modify click condition to check exact scan count to view score    
    
--Name : vishakha thorave    
--Date : 06/05/2022    
--DESC : change the date time column format as per UserProfile    
    
--Name : vishakha thorave    
--Date : 18/05/2022    
--DESC : added the new colomn for skills 

--Name : Aravindhan. R    
--Date : 14-Jun-2024
--DESC : added IsReqPipelined added
-- =============================================    
-- Add the parameters for the stored procedure here    
-- EXEC Usp_SC_Get_JobRequirements 128256, 227
@RequirementID INT = 0,    
@ClientID INT = 0,    
@TalentChannelID INT = 3    
AS    
     BEGIN    
         SET NOCOUNT ON;    
         BEGIN TRY    
      
     -- SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID = @ClientID    
    
     SELECT rm.RequirementID    
      ,rm.PositionsOpened    
      ,rm.Slots    
      ,rm.RequirementCode    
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
      ,AM.Address1 as Location    
      ,vw_Add.MainAddress    
      ,vw_Add.BaseAddress    
      ,JTM.JobTypeText    
      ,'SourcePros' Source    
      ,RR.BillRateFromClient    
      ,PRT.PayRateTypeText    
      --,JCS.LAI    
      --,JCS.PAI    
      ,RI.TAI AS LAI    
      ,RI.AAI AS PAI     
      ,ISNULL(Jpt.JobCollectionID,RPT.JobcollectionID) AS CollectionID     
      ,Experience    
      ,ROT.Description RemoteOptionType    
      ,SM.StatusName,    
      ZM.ZIPCode,    
      JobcollectionID =  ISNULL(RPT.JobcollectionID, 0),     
      RM.ClientID,    
      CM.ClientName,    
      RQS.Skills,    
      CONVERT(VARCHAR, RI.ScoreDate ,107) AS ScoreDate,    
      CONVERT(VARCHAR, SR.StartDateUtc ,107) AS EAIScoreDate,    
      COALESCE((SELECT COUNT(1)ScannedEditCount FROM TalentArbor.dbo.ScannedViewJob SVJ WITH(NOLOCK)    
                       WHERE JobcollectionID  =Jpt.JobcollectionID    
                       GROUP BY JobCollectionID),0) ScannedEditCount,
      IsActivePipelined=(SELECT TOP 1 IsActive FROM 
								RequirementPipelineTxn rpt
								WHERE rpt.PipeLinedRequirementID=@RequirementID
								ORDER BY CreatedDate DESC
								)
      from RequirementMaster rm WITH(NOLOCK)    
      left join JobTitleMaster JT WITH (NOLOCK)      
      on JT.JobTitleID = rm.JobTitleID    
      left join RequirementSkill RQS WITH (NOLOCK)      
         on RQS.RequirementID = rm.RequirementID    
      left join RequirementLocation RL WITH (NOLOCK)      
      on RL.RequirementID = rm.RequirementID    
      left join AddressMaster AM WITH (NOLOCK)      
      on RL.AddressID = AM.AddressID    
         LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
       on vw_add.AddressID=AM.AddressID    
      LEFT OUTER JOIN ZIPCodeMaster AS ZM     
      ON AM.ZIPCodeID = ZM.ZIPCodeID    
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
      left Join JobCollectionScore JCS WITH (NOLOCK)     
      on JCS.JobCollectionID =Jpt.JobcollectionID    
      left join JobCollectionSurveyTxn JS WITH (NOLOCK)     
      on JS.JobCollectionID =JPT.JobcollectionID    
     left join SurveyResponse SR WITH (NOLOCK)     
      on SR.SurveyResponseId =JS.SurveyResponseID    
      left join StatusMaster SM WITH (NOLOCK)     
      on SM.StatusID =Rs.StatusID    
      LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)     
      ON CM.ClientID = RM.ClientID     
      LEFT OUTER JOIN RequirementProcessTxn RPT WITH (NOLOCK)     
      ON RPT.RequirementID = RM.RequirementID     
     LEFT JOIN UserMaster CreateUser WITH(NOLOCK)    
      ON CreateUser.UserID=RM.CreatedBy    
     LEFT JOIN UserMaster ModifiedUser WITH(NOLOCK)    
      ON ModifiedUser.UserID=RM.ModifiedBy         
      where rm.RequirementID =@RequirementID     
      And rm.ClientID =@ClientID                        
         END TRY    
         BEGIN CATCH    
             EXEC dbo.Usperrorhandling;    
         END CATCH;    
         SET NOCOUNT OFF;    
     END

GO

