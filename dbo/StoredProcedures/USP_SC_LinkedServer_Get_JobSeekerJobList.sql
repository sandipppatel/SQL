CREATE PROCEDURE [USP_SC_LinkedServer_Get_JobSeekerJobList]           
-- =============================================          
/*          
Author   : Vishakha thorave          
Created date : 25th April 2022          
Description  : Get candidate Profile          
Parameter  : EXEC [USP_SC_LinkedServer_Get_JobSeekerJobList] '681117E1-BB97-4DCF-9839-28677E1EB487',2          
=============================================          
*/          
@LinkID VARCHAR(36),          
@JobActivityTypeID INT = 0          
AS          
    BEGIN          
        BEGIN TRY          
            SET NOCOUNT ON;          
             
   DECLARE @CandidateID INT=0          
   DECLARE @SACandidateID INT=0          
          
 CREATE TABLE #BasicTemp(JobTitleText VARCHAR(150)         
    ,RequirementJobDescription VARCHAR(MAX)        
    ,RequirementDuration  VARCHAR(150)         
    ,CategoryName VARCHAR(100)         
    ,JobTypeText VARCHAR(100)         
    ,RemoteOptionType VARCHAR(100)         
    ,RequirementID INT      
    ,DepartmentName VARCHAR(150)         
    ,ClientName VARCHAR(200)         
    ,Location VARCHAR(500)         
    ,CreatedDate datetime      
    ,AppliedDate datetime      
    ,ClientID int       
    ,ApplicationStatus VARCHAR(100)         
    ,LastViewdDate datetime      
    ,IsSavedThrough BIT       
    ,IsApplyThrough BIT      
    ,ViewDate datetime      
    ,TalentChannelID INT      
    );         
      
 -- Step 1: Get the linked server details      
       
        
 DECLARE @query NVARCHAR(MAX);        
 DECLARE @params NVARCHAR(MAX);        
      
 select Row_Number()Over(Order by LinkedServerID) RowNum       
  ,LinkedServerID      
  ,LinkedServerName      
  ,DatabaseName      
  ,IsLinkedServer      
  ,IsActive      
  ,TalentChannelID      
  ,CompanyID      
  into #tmp      
  from linkedservermaster WHERE TalentChannelID in(2,3)      
        
 DECLARE @Min INT=1      
 DECLARE @Max INT=0      
       
      
      
      
 select @MAx=MAX(RowNum) FROM #tmp      
 WHILE(@Min<=@Max)      
  BEGIN      
       
  DECLARE          
   @IsLinked BIT,        
   @LinkedServerName NVARCHAR(100),        
   @DatabaseName NVARCHAR(100),@TalentChannelID int=0      
   ,@CompanyID INT=0,@IsLinkedServer BIT=0;      
      
   SELECT @LinkedServerName=LinkedServerName      
    ,@DatabaseName=DatabaseName       
    ,@TalentChannelID=TalentChannelID      
    ,@CompanyID=CompanyID      
    FROM #tmp WHERE RowNum=@Min      
      
  -- Step 2: If linked server exists, perform MERGE operation      
  IF(@IsLinkedServer = 0 )      
   BEGIN          
    SET @CandidateID=0          
    select @CandidateID=CandidateID FROM TalentArbor.dbo.CandidateMaster with(nolock) WHERE linkID=@LinkID      
     AND CompanyID=@CompanyID          
          
      
          
           
    insert into #BasicTemp(JobTitleText,RequirementJobDescription       
    ,RequirementDuration           
    ,CategoryName      
    ,JobTypeText         
    ,RemoteOptionType         
    ,RequirementID       
    ,DepartmentName       
    ,ClientName        
    ,Location         
    ,CreatedDate       
    ,AppliedDate       
    ,ClientID        
    ,ApplicationStatus          
    ,LastViewdDate       
    ,IsSavedThrough      
    ,IsApplyThrough      
    ,ViewDate      
    ,TalentChannelID)      
      
    select JT.JobTitleText          
      ,RM.RequirementJobDescription          
      ,CASE          
        WHEN RM.JobTypeID = 5          
        THEN 'Permanent'          
        ELSE ISNULL(RM.RequirementDuration, '0')          
       END AS RequirementDuration          
      ,CAT.CategoryName           
      ,JTM.JobTypeText          
      ,OTM.DisplayCaption RemoteOptionType           
      ,Rm.RequirementID          
      ,DM.DepartmentName          
      ,CM.ClientName          
      ,vw_Add.BaseAddress as Location          
      ,RM.CreatedDate           
      ,S.SelectionDate AS AppliedDate          
      ,Cm.ClientID           
      ,CASE            
        WHEN A.actionId in (5) THEN 'Interview'       
     WHEN A.actionId in (8) THEN 'Not Selected'            
     WHEN A.actionId in (1,2) THEN 'Applied'           
     WHEN A.actionId in (6,7) THEN 'Hired'            
     WHEN A.actionId in (3,4) THEN 'Hired'            
        ELSE 'NA'            
  END ApplicationStatus,          
      LV.CreatedDate LastViewdDate,          
       IsSavedThrough =          
        CASE          
         WHEN EXISTS (SELECT          
            1          
           FROM TalentArbor.dbo.CandidateRequirementActivityTxn CRA WITH (NOLOCK)          
           WHERE CRA.RequirementID = RM.RequirementID          
           AND Candidateid = @CandidateID          
           AND JobActivityTypeID = 2) THEN 1          
         ELSE 0          
        END,          
       IsApplyThrough =          
        CASE          
         WHEN EXISTS (SELECT          
            1          
           FROM TalentArbor.dbo.CandidateRequirementActivityTxn CRA WITH (NOLOCK)          
           WHERE CRA.RequirementID = RM.RequirementID          
           AND Candidateid = @CandidateID          
           AND JobActivityTypeID = 1) THEN 1          
         ELSE 0          
        END,            
      (select top 1 JobActivityDate from TalentArbor.dbo.CandidateRequirementActivityTxn RA where RA.CandidateID = T.CandidateID and RA.RequirementID = T.RequirementID          
      order by JobActivityDate desc) ViewDate          
      ,TalentChannelID=CASE WHEN RM.CompanyID=14 THEN 2 ELSE 3 END      
     from TalentArbor.dbo.CandidateRequirementActivityTxn T with (nolock)          
     inner join TalentArbor.dbo.RequirementMaster RM with (nolock)          
     on RM.RequirementID = T.RequirementID          
     inner join TalentArbor.dbo.JobTitleMaster JT with (nolock)           
     on JT.JobTitleID = RM.JobTitleID          
     Left join TalentArbor.dbo.CandidateLastViewTxn LV with (nolock)           
     on LV.RequirementID = RM.RequirementID and LV.CandidateID = T.CandidateID          
     left join TalentArbor.dbo.Selection S with (nolock)          
     on RM.RequirementID = s.RequirementID  and s.CandidateID=T.CandidateID          
     left join TalentArbor.dbo.SingleSelection ss with (nolock)           
     on SS.SelectionID = s.SelectionID          
     left join TalentArbor.dbo.ActionMaster A with (nolock)           
     on A.ActionID = SS.ActionID          
     inner join TalentArbor.dbo.JobTypeMaster JTM with (nolock)           
     on JTM.JobTypeID = RM.JobTypeID          
     left join TalentArbor.dbo.RemoteOptionTypeMaster OTM with (nolock)           
     on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID          
     left join TalentArbor.dbo.DepartmentMaster DM with (nolock)           
     on DM.DepartmentID = RM.DepartmentID          
     LEFT OUTER JOIN TalentArbor.dbo.ClientMaster CM WITH (NOLOCK)           
     ON CM.ClientID = RM.ClientID          
     LEFT JOIN TalentArbor.dbo.RequirementLocation RL WITH (NOLOCK)           
     ON RL.RequirementID = rm.RequirementID          
     LEFT JOIN TalentArbor.dbo.AddressMaster AM WITH (NOLOCK)           
     ON RL.AddressID = AM.AddressID          
     LEFT JOIN TalentArbor.dbo.vw_SC_AddressDetail vw_Add WITH (NOLOCK)           
     ON vw_add.AddressID=AM.AddressID          
     LEFT JOIN TalentArbor.dbo.CategoryMaster CAT WITH (NOLOCK)           
    ON RM.CategoryID = CAT.CategoryID          
     where T.CandidateID = @CandidateID          
     and T.JobActivityTypeID = @JobActivityTypeID           
           
   END      
  SET @min=@min+1      
 END      
  DROP TAble #tmp      
           
      
   
  select JobTitleText    
      ,RequirementJobDescription          
      ,RequirementDuration          
      ,CategoryName           
      ,JobTypeText          
      ,RemoteOptionType           
      ,RequirementID          
      ,DepartmentName          
      ,ClientName          
      ,Location          
      ,CreatedDate           
      ,AppliedDate          
      ,ClientID           
      ,ApplicationStatus          
      ,LastViewdDate          
      ,IsSavedThrough    
      ,IsApplyThrough            
      ,ViewDate        
      ,TalentChannelID     
  from #BasicTemp     
  union all    
 select JobTitle    
      ,JobDescription          
      ,'' AS RequirementDuration          
      ,'' as CategoryName           
      ,'' as JobTypeText          
      ,'' as RemoteOptionType           
      ,Rm.JobCollectionID as RequirementID      
      ,'' as DepartmentName          
      ,Client as ClientName          
      ,CityName as Location          
      ,JobScrapedDate as CreatedDate           
      ,'' AS AppliedDate          
      ,0 as ClientID           
      ,'NA' ApplicationStatus,          
      RM.CreatedDate as  LastViewdDate,          
       IsSavedThrough =1,    
       IsApplyThrough =0,            
      ViewDate=(select top 1 JobActivityDate from CandidateRequirementActivityTxn RA     
    where RA.CandidateID = T.CandidateID and RA.JobCollectionID = T.JobCollectionID AND     
     RA.JobActivityTypeID=2    
      order by JobActivityDate desc)           
      ,TalentChannelID=0    
     from CandidateRequirementActivityTxn T with (nolock)          
     inner join jobcollection RM with (nolock)          
     on RM.JobCollectionID = T.JobCollectionID          
     inner join CandidateMaster CAM with(nolock) ON CAM.CandidateID=T.CandidateID
     where CAM.LinkID= @LinkID
     and T.JobActivityTypeID = @JobActivityTypeID     

  drop table #BasicTemp    
      END TRY          
        BEGIN CATCH          
            EXEC uspErrorHandling;          
        END CATCH;          
    END;

GO

