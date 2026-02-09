CREATE PROCEDURE [Beta_Usp_Maps_CandidateList]        
-- =============================================        
-- Author:  Brijesh kumar     
-- Create date: 12-June-2024        
-- Description: Candidate listing for maps skill        
-- =============================================      
--Change history   
--No           Name            Date                        Reason                     Change     
-- ===================================================================   
 @PageNo                  INT           = 1,        
 @PageSize                INT           = 50,        
 @SearchString            VARCHAR(1500) = null,        
 @OrderBy                 VARCHAR(50)   = 'CreatedDate',        
 @SortBy                  VARCHAR(5)    = 'DESC',        
 @UserID      INT     = 0,        
 @SkillID      INT     = 0,        
 @SkillName    VARCHAR(150)     = '',        
 @CountryID      INT     = 1,        
 @StateID      INT     = 0,        
 @CityID      INT     = 0,        
 @IsExport INT = 0        
AS        
BEGIN        
SET NOCOUNT ON;        
        
    -- Insert statements for procedure here        
 BEGIN TRY     
 IF @CountryID IS NULL    
 BEGIN    
  SET @CountryID = 0    
 END    
 IF @StateID IS NULL    
 BEGIN    
  SET @StateID = 0    
 END    
 IF @CityID IS NULL    
 BEGIN    
  SET @CityID = 0    
 END    
 IF @SearchString IS NULL OR @SearchString = ''    
 BEGIN    
  SET @SearchString = '""'    
 END        
        
   DECLARE @FirstRec INT        
            SELECT @FirstRec = (@PageNo - 1) * @PageSize;        
          
   DECLARE @Skill Varchar(150) = NULL;        
   Select Top 1 @Skill  = [DATA] FROM dbo.Split(@SkillName,'[');        
        
 DECLARE @cnt INT  = 1        
    DECLARE @CndIDs TABLE(CandidateID INT, ID INT);     
  
 IF Object_ID('TEMPDB..#CandLists') IS NOT NULL        
        BEGIN        
            DROP TABLE #CandLists;        
        END   
  
SELECT DISTINCT CIM.CandidateID, RTRIM( LTRIM(UPPER(CSM.SkillName))) SkillName   
 INTO #CandLists  
     FROM AIDATALAkE.DBO.CandidateSkillsMetaData CSM WITH (NOLOCK)     
     INNER JOIN AIDATALAkE.DBO.CandidateInformationMetaData CIM WITH (NOLOCK) ON CSM.CandidateInformationMetaDataID = CIM.CandidateInformationMetaDataID     
      AND CIM.SourceID=1    
     INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = CIM.CandidateID     
     INNER JOIN VW_AddressDetail VAD WITH(NOLOCK) ON VAD.AddressID = CCT.AddressID    
     WHERE CIM.SourceID is not null   
  AND CIM.CandidateID is not null AND VAD.Latitude is not null ---SkillName = 'MS SQL Server'    
        AND ((@CountryID = 0 and 1 = 1)  OR (@CountryID > 0 and VAD.CountryID = @CountryID))    
  AND ((@StateID = 0 and 1 = 1)  OR (@StateID > 0 and VAD.StateID = @StateID))    
  AND ((@CityID = 0 and 1 = 1) OR (@CityID > 0 and VAD.CityID = @CityID))    
  AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CIM.CandidateID)    
  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK)     
       WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CIM.CandidateID)    
   AND EXISTS(Select 1 from CandidateMaster CM WITH(NOLOCK) Where CM.CandidateID  = CIM.CandidateID    
   AND cm.ProfileUpdatedOn >= dateadd(year, -2, getdate()))    
   AND ((@Skill IS NULL and 1 = 1) OR (@Skill is not null   
     AND TRIM(CSM.SkillName) = TRIM(@Skill)))  ----Commented Temporary   
     
      
  
  
  ;WITH SSS as(  
      SElect CCT.CandidateID      
    ,Portal=1 --1 for sourcevets and 2 comming from TSC database and 3 For SourcePros      
    ,VAD.Latitude      
    ,VAD.Longitude    
  from #CandLists C  
   INNER JOIN candidateContactTxn CCT WITH (NOLOCK) ON CCT.candidateID = C.CandidateID       
   INNER JOIN VW_AddressDetail VAD WITH (NOLOCK) ON VAD.AddressID = CCT.AddressID   
   )  
   INSERT INTO @CndIDs(CandidateID, ID)    
   SElect CandidateID , Count(1) from SSS GROUP BY CandidateID  
  
      
 --Select * from @CndIDs  
  
------------------------------------------------------------        
 IF Object_ID('TEMPDB..#FinalCandidatesListMaps') IS NOT NULL        
        BEGIN        
            DROP TABLE #FinalCandidatesListMaps;        
        END        
 CREATE TABLE #FinalCandidatesListMaps (CandidateID INT, TotalCNT INT, SR INT IDENTITY (1,1))    
   
 Insert into  #FinalCandidatesListMaps(CandidateID)  
 Select CandidateID from @CndIDs  
  
  
--------------------Get CandidateStages -----------------------------------------  
  
 IF Object_ID('TEMPDB..#CandidateStages') IS NOT NULL      
        BEGIN      
            DROP TABLE #CandidateStages;      
        END      
 CREATE TABLE #CandidateStages (ID INT IDENTITY (1,1),CandidateID INT, CandidateStages Varchar (Max) )   
  
;WITH DistinctActions AS (  
    SELECT DISTINCT  
        S1.CandidateID,  
        CONCAT(AM.ActionName, '(', RM.RequirementCode, ')') AS ActionRequirement  
    FROM Selection S1 WITH (NOLOCK)  
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID  
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID  
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S1.RequirementID = RM.RequirementID  
    WHERE S1.CandidateID In (Select CandidateID from #FinalCandidatesListMaps)
	AND SS.ActionID >= 3
)  
INSERT INTO #CandidateStages (CandidateID,CandidateStages)  
SELECT  
    CandidateID,  
    STRING_AGG(ActionRequirement, ', ') AS CandidateStage  
FROM DistinctActions  
GROUP BY CandidateID;  
  
------------------------------------------------------------------------  
  
  
  
 IF @IsExport = 1        
  BEGIN        
;WITH CTE AS (        
  SELECT CM.CandidateID,        
    CM.CompanyID,        
                ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName,        
                CM.Email,           
    CM.Home,        
                CM.Mobile,        
                CM.Fax,        
                CM.Work,        
                CM.WorkExt,        
                canM.CreatedDate,        
                PreferredCity =         
                    STUFF((        
                            SELECT ', '+ RCityM.CityName        
                            FROM CandidateRelocation CRL WITH (NOLOCK)        
                                INNER JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID        
                            WHERE CRL.CandidateID = cm.CandidateID        
                            FOR XML PATH('')        
                        ), 1, 2, ''),        
                PreferredState =         
                    STUFF((        
                            SELECT ', '+ RSM.StateName        
                            FROM CandidateRelocation CRL WITH (NOLOCK)        
                                INNER JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = CRL.StateID        
                            WHERE CRL.CandidateID = cm.CandidateID        
                            FOR XML PATH('')        
                        ), 1, 2, ''),        
    (        
     SELECT ISNULL(        
                        STUFF((        
                           SELECT ', '+ CandidateTypeText        
                                FROM CandidateTypeMaster CTT WITH (NOLOCK)        
                                    INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK) ON CTT.CandidateTypeId = CTX.CandidateTypeId         
                                WHERE CTX.CandidateID = CM.CandidateID        
        GROUP BY CandidateTypeText        
                                FOR XML PATH('')        
                            ), 1, 1, ''), '-')        
    ) AS CandidateType,        
                RCreate = (        
                    SELECT TOP 1 CreatedDate        
                    FROM CandidateResume WITH (NOLOCK)        
                    WHERE CandidateID = CM.CandidateID        
                    ORDER BY CreatedDate DESC),        
    TotalCNT as TotalCount,        
                CM.CityID,        
                CM.StateID,        
                CM.CityName,        
                CM.StateName,      
    CM.CandidateAddress,    
    (        
     SELECT ISNULL(        
                        STUFF((        
                                SELECT ', '+ CASE WHEN U.UserID = 1 THEN 'Website application' ELSE DisplayUserName END        
                                FROM UserMaster U WITH (NOLOCK)        
        INNER JOIN RoleMaster RLM WITH (NOLOCK) ON U.RoleID = RLM.RoleID        
                                WHERE U.UserID IN (        
                                        SELECT UserID FROM CandidateAssignTxn WITH (NOLOCK) WHERE CandidateID = CM.CandidateID        
                                        UNION        
                                        SELECT AssignedJobCoach FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = CM.CandidateID)         
                                    AND RLM.CompanyUserTypeID in (3,4)      
 ORDER BY UserID        
                                FOR XML PATH('')        
                            ), 1, 1, ''), '-')        
    ) AS JobCoaches,(SELECT TOP 1 SourceText FROM CandidateSourceMaster WITH (NOLOCK) WHERE CandidateSourceMasterID = canM.CandidateSourceMasterID) AS SourceText,        
    (SELECT TOP 1 SourceText FROM CandidateSourceTxn WITH (NOLOCK) WHERE CandidateSourceTxnID = canM.CandidateSourceTxnID) AS SecondarySourceText,  
 canM.CandidateCode ,  
 CS.CandidateStages  
    FROM #FinalCandidatesListMaps TT WITH (NOLOCK)    
 LEFT JOIN #CandidateStages CS WITH (NOLOCK) ON TT.CandidateID=CS.CandidateID        
    INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON TT.CandidateID = CM.CandidateID        
   INNER JOIN CandidateMaster canM WITH(NOLOCK) ON canM.CandidateID = CM.CandidateID         
   LEFT JOIN  CandidateSourceMaster CSM WITH (NOLOCK) ON  CSM.CandidateSourceMasterID = canM.CandidateSourceMasterID        
   ) SELECT CandidateID,CompanyID,CandidateName,Email,Home,Mobile,Fax,Work,WorkExt,CreatedDate,        
   PreferredCity,PreferredState,CandidateType, RCreate,count(0) over() as TotalCount,CityID,StateID,CityName,StateName,CandidateAddress,JobCoaches,SourceText,SecondarySourceText ,CandidateCode        
    ,0 AS RestrictVisibility  
 ,CandidateStages  
   FROM CTE WHERE ((@SearchString <> '""' AND         
   CandidateName+Email+isnull(Mobile,0)+isnull(Work,0)+isnull(Fax,0)+ isnull(SourceText,'')+isnull(SecondarySourceText,'')+isnull(JobCoaches,'')         
   like '%' + upper(@SearchString) + '%')  OR (@SearchString = '""' AND 1 = 1))    
   ORDER BY           
                CASE WHEN @OrderBy = 'CreatedDate' AND @SortBy='ASC'  THEN CreatedDate END ASC,        
                CASE WHEN @OrderBy = 'CreatedDate' AND @SortBy='DESC' THEN CreatedDate END DESC        
 END;        
    ELSE        
    BEGIN         
    ;WITH CTE AS (        
  SELECT CM.CandidateID,        
    CM.CompanyID,        
                ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName,        
                CM.Email,           
    CM.Home,        
                CM.Mobile,        
                CM.Fax,        
                CM.Work,        
                CM.WorkExt,        
                canM.CreatedDate,        
                PreferredCity =         
                    STUFF((        
                            SELECT ', '+ RCityM.CityName        
                            FROM CandidateRelocation CRL WITH (NOLOCK)        
                                INNER JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID        
                            WHERE CRL.CandidateID = cm.CandidateID        
                            FOR XML PATH('')        
                        ), 1, 2, ''),        
                PreferredState =         
                    STUFF((        
                            SELECT ', '+ RSM.StateName        
                            FROM CandidateRelocation CRL WITH (NOLOCK)        
                                INNER JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = CRL.StateID        
                            WHERE CRL.CandidateID = cm.CandidateID        
                            FOR XML PATH('')        
                        ), 1, 2, ''),        
    (        
     SELECT ISNULL(        
                        STUFF((        
                                SELECT ','+ CandidateTypeText        
                                FROM CandidateTypeMaster CTT WITH (NOLOCK)        
                                    INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK) ON CTT.CandidateTypeId = CTX.CandidateTypeId         
                                WHERE CTX.CandidateID = CM.CandidateID        
        GROUP BY CandidateTypeText        
                                FOR XML PATH('')        
                            ), 1, 1, ''), '-')        
    ) AS CandidateType,        
                RCreate = (        
                    SELECT TOP 1 CreatedDate        
                    FROM CandidateResume WITH (NOLOCK)        
                    WHERE CandidateID = CM.CandidateID        
                    ORDER BY CreatedDate DESC),        
    TotalCNT as TotalCount,        
                CM.CityID,        
                CM.StateID,        
                CM.CityName,        
                CM.StateName,       
    cm.CandidateAddress,    
    (        
     SELECT ISNULL(        
                        STUFF((        
                                SELECT ', '+ CASE WHEN U.UserID = 1 THEN 'Website application' ELSE DisplayUserName END        
                                FROM UserMaster U WITH (NOLOCK)        
        INNER JOIN RoleMaster RLM WITH (NOLOCK) ON U.RoleID = RLM.RoleID        
               WHERE U.UserID IN (        
                                        SELECT UserID FROM CandidateAssignTxn WITH (NOLOCK) WHERE CandidateID = CM.CandidateID        
                                        UNION        
                                        SELECT AssignedJobCoach FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = CM.CandidateID)         
                                    AND RLM.CompanyUserTypeID in (3,4)       
                                ORDER BY UserID        
                                FOR XML PATH('')        
                            ), 1, 1, ''), '-')        
    ) AS JobCoaches,(SELECT TOP 1 SourceText FROM CandidateSourceMaster WITH (NOLOCK) WHERE CandidateSourceMasterID = canM.CandidateSourceMasterID) AS SourceText,        
    (SELECT TOP 1 SourceText FROM CandidateSourceTxn WITH (NOLOCK) WHERE CandidateSourceTxnID = canM.CandidateSourceTxnID) AS SecondarySourceText,  
 canM.CandidateCode ,  
 CS.CandidateStages  
    FROM #FinalCandidatesListMaps TT WITH (NOLOCK)    
 LEFT JOIN #CandidateStages CS WITH (NOLOCK) ON TT.CandidateID=CS.CandidateID       
    INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON TT.CandidateID = CM.CandidateID        
   INNER JOIN CandidateMaster canM WITH(NOLOCK) ON canM.CandidateID = CM.CandidateID         
   LEFT JOIN  CandidateSourceMaster CSM WITH (NOLOCK) ON  CSM.CandidateSourceMasterID = canM.CandidateSourceMasterID        
   ) SELECT CandidateID,CompanyID,CandidateName,Email,Home,Mobile,Fax,Work,WorkExt,CreatedDate,        
   PreferredCity,PreferredState,CandidateType, RCreate,count(0) over() as TotalCount,CityID,StateID,CityName,StateName,CandidateAddress,JobCoaches,SourceText,SecondarySourceText,CandidateCode         
   ,0 AS RestrictVisibility  
   ,CandidateStages  
   FROM CTE WHERE ((@SearchString <> '""' AND         
   CandidateName+Email+isnull(Mobile,0)+isnull(Work,0)+isnull(Fax,0)+ isnull(SourceText,'')+isnull(SecondarySourceText,'')+isnull(JobCoaches,'')         
   like '%' + upper(@SearchString) + '%')  OR (@SearchString = '""' AND 1 = 1))  ORDER BY           
                CASE WHEN @OrderBy = 'CreatedDate' AND @SortBy='ASC'  THEN CreatedDate END ASC,        
                CASE WHEN @OrderBy = 'CreatedDate' AND @SortBy='DESC' THEN CreatedDate END DESC        
                 
     OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY        
             OPTION(RECOMPILE);        
    END        
        
  END TRY        
 BEGIN CATCH        
  EXEC uspErrorHandling;        
 END CATCH        
        
 SET NOCOUNT OFF;          
END

GO

