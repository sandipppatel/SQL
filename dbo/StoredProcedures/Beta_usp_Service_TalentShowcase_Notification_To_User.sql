CREATE PROCEDURE  [dbo].[Beta_usp_Service_TalentShowcase_Notification_To_User]  
--Author  : Haresh Kyada  
--Created On : 05/10/2021  
--Parameters : Exec [Beta_usp_Service_TalentShowcase_Notification_To_User]  
  
AS  
BEGIN  
 BEGIN TRY  
    
  SET NOCOUNT ON  
 -- SELECT * FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='TalentArborURL.UAT'  
   
     
    
  DECLARE @SiteUrl VARCHAR(500)  
  SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='TalentArborURL.UAT'  
  DECLARE @bodyMsg nvarchar(max)  
  DECLARE @subject nvarchar(max)  
  DECLARE @tableHTML nvarchar(max)  
  DECLARE @Table NVARCHAR(MAX) = ''  
  
  declare @StartDate datetime2  
  declare @EndDate datetime2  
  set @StartDate = cast (GetDate()-4 as DATE)   
  set @EndDate = DATEADD(ns, -100, DATEADD(s, 86400, @StartDate))  
  
 ---- SELECT @StartDate, @EndDate          
    
  DECLARE  @FlagID INT  
  SELECT @FlagID=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='Flag.TalentShowCase'  
    
    --SELECT ROW_NUMBER() Over (partition by SRM.CandidateID order by SRM.score DESC ) rno ,SRM.CandidateID, SRM.RequirementID, 
    --        CONCAT(RM.RequirementCode,' - ' , CAST(SRM.Score  as varchar(5))) Score, SRM.CreatedDate
    --FROM ResumeMatch SRM WITH (NOLOCK)   
    --INNER JOIN CandidateFlag CF WITH(NOLOCK) ON CF.CandidateID=SRM.CandidateID  
    --INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SRM.RequirementID
    --WHERE CF.FlagID=@FlagID  
    --AND SRM.CreatedDate between  @StartDate and @EndDate              
    --order by SRM.CreatedDate desc
  

    
  SELECT ROW_NUMBER() Over (partition by SRM.CandidateID order by SRM.score DESC ) rno ,SRM.CandidateID, SRM.RequirementID, 
            CONCAT(RM.RequirementCode,' | Score: ' , CAST(SRM.Score  as varchar(5))) Score
    INTO #ResumeDetail
  FROM ResumeMatch SRM WITH (NOLOCK)   
    INNER JOIN CandidateFlag CF WITH(NOLOCK) ON CF.CandidateID=SRM.CandidateID  
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SRM.RequirementID
    INNER JOIN requirementstatustxn rt on rm.requirementid = rt.requirementid
    WHERE CF.FlagID=@FlagID and RT.StatusID in (1, 10, 11) and RM.CompanyID = 1  
    AND SRM.CreatedDate between  @StartDate and @EndDate              
     --AND SRM.CreatedDate between  '2025-04-19 00:00:07.627' and '2025-04-19 23:59:07.627'
  
  
    SELECT tmp.rno  
    ,tmp.CandidateID  
    ,Score = (Select CAST( Count(1) as Varchar(5)) from #ResumeDetail t Where t.CandidateID = tmp.CandidateID )
            --(Select Stuff( ( Select ', '+ Score from #ResumeDetail t Where t.CandidateID = tmp.CandidateID For xml path('') )
            --    ,1,1,''))
    ,CandidateName = ISNULL(CM.FirstName,'') + ' ' + ISNULL(CM.LastName,'')  
    --,CM.Email  
    ,CandidateSkills=ISNULL(STUFF((  
       SELECT top 30 ', ' + sm.SkillName  
       FROM SkillMaster SM WITH (NOLOCK)  
        INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID  
        INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID  
        INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID  
       WHERE CR.CandidateID = Cm.CandidateID   
        
       FOR XML Path('')  
       ), 1, 1, ''),'')  
    ,AD.BaseAddress  

    --,RequirementCount=(SELECT COUNT(0) FROM ResumeMatch RM WITH(NOLOCK) WHERE RM.CandidateID=tmp.CandidateID   
    --     AND NOT EXISTS (Select 1 from Selection S WITH(NOLOCK) Where S.RequirementID = RM.RequirementID and S.CandidateID =  RM.CandidateID))
         


   INTO #TmpResult  
   FROM #ResumeDetail tmp  
   INNER JOIN CandidateMaster CM with(nolock)  
    ON tmp.CandidateID=CM.CandidateID  
   LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)  
    ON CCT.CandidateID=CM.CandidateID  
   LEFT JOIN Beta_vw_AddressDetail AD WITH(NOLOCK)  
    ON AD.AddressID=CCT.AddressID  
   where rno=1  
   Order by tmp.Score DESC  
  
--- SELECT * FROM #TmpResult
     
  IF (SELECT COUNT(0) FROM #TmpResult)>0  
   BEGIN  

    SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +  
     '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;"><a href="'+@SiteUrl+'/TalentManagement/Candidate/Details?id='+ltrim(rtrim(str(CandidateID)))+'">'+ CandidateName+ '</a></td>' +       
     '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ BaseAddress + '</td>' +  
     '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ CandidateSkills + '</td>' +  
     ----'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;">'+ Score  + '</td>' +  
     '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align:left;"><a href="'+@SiteUrl+'/TalentManagement/Assessment/AssingSingleRequirement?cid='+ltrim(rtrim(str(CandidateID)))+'">'+ STR(Score)+ '</a></td>' +					
     '</tr>'  
    FROM #TmpResult Order by Score DESC  
     
    SET @tableHTML =  
     N'<table  border="1" align="center" cellpadding="2" cellspacing="0" style="width: 100%;font-family: arial,helvetica,sans-serif;text-align: center;margin: 0px;width: -webkit-fill-available;" >' +  
     N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">  
     <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate Name</th>  
     <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Address</th>  
     <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Skills</th>  
     <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Total Jobs</th>  
     </tr>' + @Table + N'</table>'  
      
    SELECT @tableHTML as html  
   END  
    
   DROP TABLE #TmpResult 
   DROP TABLE #ResumeDetail
  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

