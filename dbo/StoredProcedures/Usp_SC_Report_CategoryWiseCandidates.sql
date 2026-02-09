  
      
CREATE PROCEDURE [Usp_SC_Report_CategoryWiseCandidates]        
-- ===========================================================        
-- Author:  JAimin Patel        
-- Create date: 12/12/2024        
-- Description: To get report for candidates category        
-- EXEC Usp_SC_Report_CategoryWiseCandidates @PageNo = 1,@PageSize = 2000, @StartDate = '2024-01-01',@EndDate = '2024-12-31',@CompanyID = 1    
-- EXEC Usp_SC_Report_CategoryWiseCandidates @PageNo = 1,@PageSize = 2000, @StartDate = '2024-01-01',@EndDate = '2024-12-31',@CompanyID = 14    
-- ===========================================================        
-- Change History        
-- SrNo  Updated Date  Updated By    DESC        
-- 1  28-Jan-2025   Sandip Patel   Optimized Stored Proc and Code        
-- Add the parameters for the stored procedure here        
--DECLARE        
  @PageNo               INT = 1,        
  @PageSize             INT = 10,        
  @StartDate            DATETIME =NULL,--N'2024-10-01', --N'2010-06-01',        
  @EndDate              DATETIME =NULL, --N'2024-12-31', --N'2015-09-01',        
  @FilterBy             INT = 0,        
  @UserID               INT = 0,        
  @UnverifiedCandidates BIT = 0,        
  @UnassignedCandidates BIT = 0,        
  @CountryID            INT = 0,        
  @ProviderID           INT = 0,    
  @CompanyID   INT = 1    
AS        
  BEGIN        
    -- SET NOCOUNT ON added to prevent extra result sets from        
    -- interfering with SELECT statements.        
    BEGIN try        
      SET nocount ON;         
        
      IF @PageSize IS NULL        
      SET @PageSize = 10;        
      DECLARE @firstRecord  INT, @VerificationSentTo VARCHAR(100), @TCount INT  = 0 ;      
      
      SET @firstRecord = (@pageNo - 1) * @pageSize;        
   IF Object_ID('tempdb.dbo.#CandList') IS NOT NULL    
   BEGIN    
  DROP TABLE dbo.#CandList    
   END    
   CREATE TABLE #CandList(id int IDENTITY(1,1) Primary Key, CandidateID INT )    
    
   INSERT INTO #CandList ( CandidateID )    
  SELECT DISTINCT cm.candidateid      
   FROM  candidatemaster CM WITH (nolock)        
    LEFT JOIN  supportprovidercandidateconnection CCMM WITH(nolock)  ON ccmm.candidateid = cm.candidateid  AND ccmm.statusid = 2       
                             AND ccmm.isactive = 1        
    --INNER JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID        
    LEFT JOIN candidatetypetxn CTT WITH (nolock)  ON cm.candidateid = ctt.candidateid        
    LEFT JOIN candidatecontacttxn CCT WITH (nolock)ON  cm.candidateid = cct.candidateid        
    --LEFT JOIN addressmaster AM WITH (nolock) ON am.addressid = cct.addressid        
    LEFT OUTER JOIN vw_addressdetail RL WITH (nolock) ON rl.addressid = cct.addressid        
    LEFT JOIN (  SELECT ROW_NUMBER() OVER(Partition by CandidateID  Order by         
        VerifiedDate )Srno, CandidateID, IsVerified, VerifiedDate, VerifiedBy,        
       (VerifiedDate) date            
        FROM CandidateVerificationLogTxn WITH(NOLOCK)         
        WHERE ((@StartDate IS NOT NULL            
        AND @EndDate IS NOT NULL            
        AND CAST(VerifiedDate AS DATE) between CAST(@StartDate AS DATE)            
        AND CAST(@EndDate AS DATE) )            
       OR (@StartDate IS NULL  AND @EndDate IS NULL  AND 1 = 1))        
     )        
       AS CVLT ON CVLT.CandidateID = CM.CandidateId  and CVLT.Srno = 1          
   LEFT JOIN emailnotificationtouser ENU WITH (nolock) ON cm.candidateid = enu.candidateid        
   LEFT JOIN usermaster UM WITH (nolock) ON CVLT.VerifiedBy = um.UserID       
   LEFT JOIN candidateassigntxn CAT WITH (nolock) ON cat.candidateid = cm.candidateid        
   LEFT JOIN candidatecompanymaster CCM WITH(nolock) ON ccm.candidateid = cm.candidateid AND ccm.statusid = 2        
                                                                                      AND ccm.isactive = 1        
WHERE    
((@UnverifiedCandidates = 1 AND cvlt.isverified = 0 OR cvlt.isverified IS NULL)        
     OR ( @UnverifiedCandidates = 0 AND 1 = 1))        
  AND    (( @UnassignedCandidates = 1       
   AND  (NOT EXISTS(SELECT 1        
                      FROM   candidateassigntxn CAT WITH (nolock)        
                      WHERE  candidateid = cm.candidateid )        
   AND cm.assignedjobcoach IS NULL))    
   OR  ( @UnassignedCandidates = 0 AND  1 = 1))    
       
       
    AND  (( @StartDate IS NOT NULL AND             @EndDate IS NOT NULL        
            AND Cast(cvlt.verifieddate AS DATE) >= Cast(@StartDate AS DATE)        
                AND Cast(cvlt.verifieddate AS DATE) <= Cast(@EndDate AS DATE))        
    OR ( @StartDate IS NULL AND  @EndDate IS NULL   AND  1 = 1))        
    AND  (( @FilterBy NOT IN(1,2, 3)  AND   1 = 1)        
     OR ( @FilterBy IN(1,2, 3)  AND (( @UserID = 0  AND 1 = 1)        
     OR (  @UserID <> 0  AND (um.UserID = @UserID  )))))        
 AND (( @CountryId > 0  AND  cm.countryid = @CountryId ) OR  (@CountryId = 0  AND  1=1))        
 AND (( @CompanyID > 0  AND  cm.CompanyID = @CompanyID ) OR  (@CompanyID = 0  AND  1=1))        
 AND ((  @ProviderID > 0 AND (ccmm.supportproviderid = @ProviderID))OR ( @ProviderID = 0 AND 1 = 1))     
    
    
    
 SELECT Top 1 @TCount =  ID FROM #CandList ORDER BY ID desc    
    
    
    
      ;WITH cte AS        
      (        
                      SELECT cm.candidateid AS CandidateID,        
      ROW_NUMBER() OVER (PARTITION BY cm.candidateid ORDER BY cm.candidateid) RW,      
                                      cm.candidatecode,        
                                      cm.firstname+' '+(        
                                      CASE        
                                                      WHEN cm.middlename IS NOT NULL        
                                                      AND             cm.middlename <> '' THEN cm.middlename+' '        
                                                      ELSE ''        
                                      END)+cm.lastname AS CandidateName,        
                                      cm.home,        
                                      cm.mobile As Mobile,        
                                      cm.fax,        
                                      cm.work,        
                                      cm.workext,        
                                      cm.email As Email,        
                                      cm.createddate AS ProfileCreatedOn,        
                                      (        
                                             SELECT rm.rolename        
                                             FROM   usermaster UM WITH (nolock)        
                                             JOIN   rolemaster RM WITH (nolock)        
                                             ON     um.roleid = rm.roleid        
                                             WHERE  userid = cm.createdby ) AS createdbyrole,     
                                      CASE        
                                                      WHEN cvlt.isverified = 1 THEN cvlt.verifieddate        
                                                      ELSE NULL        
                                      END AS VerifiedDate,    
                                      (        
                                           SELECT Isnull(Stuff(        
                                                    (        
                                                            SELECT ', '+CandidateTypeText            
                                                 FROM CandidateTypeMaster CTT WITH(NOLOCK)          
             INNER JOIN CandidateTypeTxn Ctx WITH (NOLOCK) ON CTT.CandidateTypeId = Ctx.CandidateTypeId           
                                                 WHERE  Ctx.CandidateID = CM.CandidateID            
                                                 ORDER BY CTT.CandidateTypeId            
                                           FOR XML PATH('') ), 1, 1, ''), '--') ) AS CandidateTypeIds,       
                                      (        
                                             SELECT displayusername        
                                             FROM   usermaster WITH (nolock)        
                 WHERE  userid = cvlt.verifiedby        
                                             AND    cvlt.isverified = 1        
                                                         
                                      ) AS VerifiedBy,        
                                      (        
                                             SELECT rm.rolename        
                                             FROM   usermaster UM WITH (nolock)        
                                             JOIN   rolemaster RM WITH (nolock)        
                                             ON     um.roleid = rm.roleid        
                                             WHERE  userid = cvlt.verifiedby        
                                             AND    cvlt.isverified = 1        
                                                           
                                      )                          AS verifiedbyrole,       
                                      Isnull(cvlt.isverified, 0) AS isverified,       
                                      (        
                                             SELECT displayusername        
                                             FROM   usermaster WITH (nolock)        
                                             WHERE  userid = enu.senderuserid ) AS VerificationSentBy,       
                                      (        
                                             SELECT Isnull(Stuff(        
                                                    (        
                                                             SELECT   ', '+displayusername        
                                                             FROM     usermaster U WITH (nolock)        
                                                             WHERE    u.userid IN        
                                                                      (        
                                                                             SELECT userid        
                                                                             FROM   candidateassigntxn WITH (nolock)        
                                                                             WHERE  candidateid = cm.candidateid        
                                                                             UNION        
                                                                             SELECT assignedjobcoach        
                                                                             FROM   candidatemaster WITH (nolock)        
                                                                             WHERE  candidateid = cm.candidateid )        
                                                             ORDER BY userid FOR xml path('') ), 1, 1, ''), '-') ) AS JobCoaches,         
                                      cm.companyid ,        
                                      rl.mainaddress AS CandidateAddress      
                                      ,ProviderName = ( Isnull(        
                                      (        
                                                 SELECT     spm.supportprovidername        
                                                 FROM       supportprovidercandidateconnection SPCC WITH(nolock)        
                                                 INNER JOIN supportprovidermaster SPM WITH(nolock)        
                                                 ON         spm.supportproviderid = spcc.supportproviderid        
                                                 WHERE      spcc.candidateid = cm.candidateid        
                                                 AND        spcc.statusid = 2        
                                                 AND        spcc.isactive = 1) , '-') )    
              
   FROM  candidatemaster CM WITH (nolock)      
    LEFT JOIN  supportprovidercandidateconnection CCMM WITH(nolock)  ON ccmm.candidateid = cm.candidateid  AND ccmm.statusid = 2       
                             AND ccmm.isactive = 1        
    --INNER JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID        
    LEFT JOIN candidatetypetxn CTT WITH (nolock)  ON cm.candidateid = ctt.candidateid        
    LEFT JOIN candidatecontacttxn CCT WITH (nolock)ON  cm.candidateid = cct.candidateid        
    --LEFT JOIN addressmaster AM WITH (nolock) ON am.addressid = cct.addressid        
    LEFT OUTER JOIN vw_addressdetail RL WITH (nolock) ON rl.addressid = cct.addressid        
    LEFT JOIN (  SELECT ROW_NUMBER() OVER(Partition by CandidateID  Order by         
        VerifiedDate )Srno, CandidateID, IsVerified, VerifiedDate, VerifiedBy,        
       (VerifiedDate) date            
        FROM CandidateVerificationLogTxn WITH(NOLOCK)         
        WHERE ((@StartDate IS NOT NULL            
        AND @EndDate IS NOT NULL            
        AND CAST(VerifiedDate AS DATE) between CAST(@StartDate AS DATE)            
        AND CAST(@EndDate AS DATE) )            
       OR (@StartDate IS NULL  AND @EndDate IS NULL  AND 1 = 1))        
     )        
       AS CVLT ON CVLT.CandidateID = CM.CandidateId  and CVLT.Srno = 1          
   LEFT JOIN emailnotificationtouser ENU WITH (nolock) ON cm.candidateid = enu.candidateid        
   LEFT JOIN usermaster UM WITH (nolock) ON CVLT.VerifiedBy = um.UserID         
   LEFT JOIN candidateassigntxn CAT WITH (nolock) ON cat.candidateid = cm.candidateid        
   LEFT JOIN candidatecompanymaster CCM WITH(nolock) ON ccm.candidateid = cm.candidateid AND ccm.statusid = 2        
                                                                                      AND ccm.isactive = 1        
WHERE    
 EXISTS (Select 1 From #CandList T WHERE  T.candidateid = CM.candidateid )    
      )      
            
      SELECT   CandidateID,CandidateCode,CandidateName,Home,Mobile,Fax,Work,WorkExt,Email,ProfileCreatedOn ,     
   CreatedByRole,VerifiedDate,CandidateTypeIds,VerifiedBy,VerificationSentBy,VerifiedByRole,IsVerified,    
   JobCoaches,CompanyID,CandidateAddress,      
   ProviderName,     
   dbo.Udf_sc_getcandidatesourcename(candidateid) AS CreatedBy,        
               (Stuff(( SELECT ', '+COALESCE(NULLIF(displayusername, ''), displayusername)        
                      FROM   (SELECT DISTINCT um.userid,        
                                             displayusername        
                                             FROM usermaster um WITH (nolock)        
                                             JOIN  emailnotificationtouser ENU WITH (nolock)ON um.useremail = enu.emailto        
                                             WHERE um.isactive = 1        
                                             AND  enu.emailsenttypeid IS NOT NULL        
                                             AND  enu.candidateid = cte.candidateid ) AS k FOR xml path('') ), 1, 1, '')) AS VerificationSentTo        
             --- dbo.UDF_CheckCompanyRestriction(2,CandidateID, @LoginUserID, NULL) as RestrictVisibility        
               ,@TCount AS totalcount        
      FROM     cte       
  WHERE RW=1      
      ORDER BY CandidateID DESC     
   offset @firstRecord rows        
      FETCH next @pageSize rows only OPTION(recompile);        
              
    
  IF Object_ID('tempdb.dbo.#CandList') IS NOT NULL    
   BEGIN    
  DROP TABLE dbo.#CandList    
   END    
    
    
      SET nocount OFF;        
    END try        
    BEGIN catch        
      IF(@@ERROR <> 0)        
      BEGIN        
        EXEC usperrorhandling;        
      END;        
    END catch;        
  END;

GO

