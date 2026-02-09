CREATE       PROCEDURE [dbo].[USP_SC_Get_JobSeekerJobList]      
    
   --EXEC  USP_SC_Get_JobSeekerJobList 1,10,2833054,2,0
--Updation Details    
--1. Abhishek Thakur  08-August-2025 Added Partner Jobs feature to get recently viewed jobs    
    @PageNo INT = 1,      
    @PageSize INT = 10,      
    @CandidateID INT = 0,      
    @JobActivityTypeID INT = 0,      
    @IsPartnerJobs BIT = 0      
AS      
BEGIN      
    BEGIN TRY      
        SET NOCOUNT ON;      
      
        -- Validate parameters to avoid invalid pagination      
        IF @PageNo < 1 SET @PageNo = 1;      
        IF @PageSize < 1 SET @PageSize = 10;      
      
        DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;      
      
        IF @JobActivityTypeID = 4 AND @IsPartnerJobs = 1      
        BEGIN
    ;WITH RequirementOrder AS
    (
        SELECT 
            CRA.RequirementID,
            ROW_NUMBER() OVER (ORDER BY MAX(CRA.JobActivityDate) DESC) AS RowNum
        FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
        WHERE CRA.CandidateID = @CandidateID
          AND CRA.JobActivityTypeID = 4   -- Only Viewed Jobs
        GROUP BY CRA.RequirementID
    )
    SELECT 
        JT.JobTitleText,          
        RM.RequirementJobDescription,          
        CASE WHEN RM.JobTypeID = 4 THEN 'Permanent'          
             ELSE ISNULL(RM.RequirementDuration, '0') END AS RequirementDuration,          
        CAT.CategoryName,           
        JTM.JobTypeText,          
        OTM.DisplayCaption AS RemoteOptionType,           
        RM.RequirementID,          
        DM.DepartmentName,          
        CM.ClientName,          
        vw_Add.BaseAddress AS Location,          
        RM.CreatedDate,           
        S.SelectionDate AS AppliedDate,          
        CM.ClientID,           
        CASE            
            WHEN A.ActionId IN (5) THEN 'Interview'            
            WHEN A.ActionId IN (8) THEN 'Not Selected'            
            WHEN A.ActionId IN (1,2) THEN 'Applied'           
            WHEN A.ActionId IN (6,7) THEN 'Hired'            
            WHEN A.ActionId IN (3,4) THEN 'Hired'            
            ELSE 'NA'            
        END AS ApplicationStatus,          
        A.ActionId AS ApplicationStatusId,      
        LV.CreatedDate AS LastViewedDate,        
        'Job Viewed' AS JobViewedStatus,   -- Always viewed since we filter JobActivityTypeID = 4
        IsSavedThrough = CASE          
            WHEN EXISTS (
                SELECT 1          
                FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)          
                WHERE CRA.RequirementID = RM.RequirementID          
                  AND CRA.CandidateID = @CandidateID          
                  AND CRA.JobActivityTypeID = 2
            ) THEN 1 ELSE 0 END,          
        IsApplyThrough = CASE          
            WHEN EXISTS (
                SELECT 1          
                FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)          
                WHERE CRA.RequirementID = RM.RequirementID          
                  AND CRA.CandidateID = @CandidateID          
                  AND CRA.JobActivityTypeID = 1
            ) THEN 1 ELSE 0 END,          
        (SELECT TOP 1 JobActivityDate      
         FROM CandidateRequirementActivityTxn RA WITH (NOLOCK)      
         WHERE RA.CandidateID = @CandidateID       
           AND RA.RequirementID = RM.RequirementID      
         ORDER BY JobActivityDate DESC) AS ViewDate,      
        TalentChannelID = Lnk.TalentChannelID,          
        COUNT(0) OVER () AS TotalCount      
    FROM RequirementOrder ro
    INNER JOIN RequirementMaster RM WITH (NOLOCK)       
        ON RM.RequirementID = ro.RequirementID      
    INNER JOIN JobTitleMaster JT WITH (NOLOCK)           
        ON JT.JobTitleID = RM.JobTitleID      
    LEFT JOIN CandidateLastViewTxn LV WITH (NOLOCK)           
        ON LV.RequirementID = RM.RequirementID       
       AND LV.CandidateID = @CandidateID      
    LEFT JOIN Selection S WITH (NOLOCK)          
        ON RM.RequirementID = S.RequirementID        
       AND S.CandidateID = @CandidateID      
    LEFT JOIN SingleSelection SS WITH (NOLOCK)           
        ON SS.SelectionID = S.SelectionID      
    LEFT JOIN ActionMaster A WITH (NOLOCK)           
        ON A.ActionID = SS.ActionID      
    INNER JOIN JobTypeMaster JTM WITH (NOLOCK)           
        ON JTM.JobTypeID = RM.JobTypeID      
    LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK)           
        ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID      
    LEFT JOIN DepartmentMaster DM WITH (NOLOCK)           
        ON DM.DepartmentID = RM.DepartmentID      
    LEFT JOIN ClientMaster CM WITH (NOLOCK)           
        ON CM.ClientID = RM.ClientID      
    LEFT JOIN RequirementLocation RL WITH (NOLOCK)           
        ON RL.RequirementID = RM.RequirementID      
    LEFT JOIN AddressMaster AM WITH (NOLOCK)           
        ON RL.AddressID = AM.AddressID      
    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)           
        ON vw_Add.AddressID = AM.AddressID      
    LEFT JOIN CategoryMaster CAT WITH (NOLOCK)           
        ON RM.CategoryID = CAT.CategoryID        
    LEFT JOIN (SELECT CompanyID, TalentChannelID 
               FROM LinkedServerMaster WITH (NOLOCK)) Lnk       
        ON Lnk.CompanyID = RM.CompanyID      
    ORDER BY ro.RowNum      
    OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY;
END

        ELSE      
        BEGIN      
             BEGIN
			CREATE TABLE #TempJobs
(
    JobTitleText                NVARCHAR(200),
    RequirementJobDescription   NVARCHAR(MAX),
    RequirementDuration         NVARCHAR(50),
    CategoryName                NVARCHAR(100),
    JobTypeText                 NVARCHAR(100),
    RemoteOptionType            NVARCHAR(100),
    RequirementID               INT,
    DepartmentName              NVARCHAR(100),
    ClientName                  NVARCHAR(200),
    Location                    NVARCHAR(500),
    CreatedDate                 DATETIME,
    JobViewedStatus             NVARCHAR(50),
    AppliedDate                 DATETIME,
    ClientID                    INT,
    ApplicationStatus           NVARCHAR(50),
    ApplicationStatusId         INT,
    LastViewedDate              DATETIME,
    IsSavedThrough              BIT,
    IsApplyThrough              BIT,
    ViewDate                    DATETIME,
    TalentChannelID             INT
);

            -- Main query for other JobActivityTypeID or non-partner jobs        
            INSERT INTO #TempJobs
(
    JobTitleText,
    RequirementJobDescription,
    RequirementDuration,
    CategoryName,
    JobTypeText,
    RemoteOptionType,
    RequirementID,
    DepartmentName,
    ClientName,
    Location,
    CreatedDate,
    JobViewedStatus,
    AppliedDate,
    ClientID,
    ApplicationStatus,
    ApplicationStatusId,
    LastViewedDate,
    IsSavedThrough,
    IsApplyThrough,
    ViewDate,
    TalentChannelID
    )
SELECT         
                JT.JobTitleText,            
                RM.RequirementJobDescription,            
                CASE            
                    WHEN RM.JobTypeID = 4 THEN 'Permanent'   -- aligned to first branch logic          
                    ELSE ISNULL(RM.RequirementDuration, '0')            
                END AS RequirementDuration,            
                CAT.CategoryName,             
                JTM.JobTypeText,            
                OTM.DisplayCaption AS RemoteOptionType,             
                RM.RequirementID,            
                DM.DepartmentName,            
                CM.ClientName,            
                vw_Add.BaseAddress AS Location,            
                RM.CreatedDate,        
				'' AS JobViewedStatus,        
                S.SelectionDate AS AppliedDate,            
                CM.ClientID,             
                CASE              
                    WHEN A.actionId IN (5) THEN 'Interview'              
                    WHEN A.actionId IN (8) THEN 'Not Selected'              
                    WHEN A.actionId IN (1,2) THEN 'Applied'             
                    WHEN A.actionId IN (6,7) THEN 'Hired'              
                    WHEN A.actionId IN (3,4) THEN 'Hired'              
                    ELSE 'NA'              
                END AS ApplicationStatus,            
                A.actionId AS ApplicationStatusId,        
                LV.CreatedDate AS LastViewedDate,            
                IsSavedThrough = CASE            
                    WHEN EXISTS (        
                        SELECT 1            
                        FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)            
                        WHERE CRA.RequirementID = RM.RequirementID            
                          AND CRA.CandidateID = @CandidateID            
                          AND JobActivityTypeID = 2        
                    ) THEN 1 ELSE 0 END,            
                IsApplyThrough = CASE            
                    WHEN EXISTS (        
                        SELECT 1            
                        FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)            
                        WHERE CRA.RequirementID = RM.RequirementID            
                          AND CRA.CandidateID = @CandidateID            
                          AND JobActivityTypeID = 1        
                    ) THEN 1 ELSE 0 END,            
                (SELECT TOP 1 JobActivityDate         
                 FROM CandidateRequirementActivityTxn RA WITH (NOLOCK)        
                 WHERE RA.CandidateID = T.CandidateID         
                   AND RA.RequirementID = T.RequirementID            
                 ORDER BY JobActivityDate DESC) AS ViewDate,            
                TalentChannelID = Lnk.TalentChannelID            
            FROM CandidateRequirementActivityTxn T WITH (NOLOCK)            
            INNER JOIN RequirementMaster RM WITH (NOLOCK)            
                ON RM.RequirementID = T.RequirementID            
            INNER JOIN JobTitleMaster JT WITH (NOLOCK)             
                ON JT.JobTitleID = RM.JobTitleID            
            LEFT JOIN CandidateLastViewTxn LV WITH (NOLOCK)             
                ON LV.RequirementID = RM.RequirementID         
               AND LV.CandidateID = T.CandidateID            
            LEFT JOIN Selection S WITH (NOLOCK)            
                ON RM.RequirementID = S.RequirementID          
               AND S.CandidateID = T.CandidateID            
            LEFT JOIN SingleSelection SS WITH (NOLOCK)             
                ON SS.SelectionID = S.SelectionID            
            LEFT JOIN ActionMaster A WITH (NOLOCK)             
                ON A.ActionID = SS.ActionID            
            INNER JOIN JobTypeMaster JTM WITH (NOLOCK)             
                ON JTM.JobTypeID = RM.JobTypeID            
            LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK)             
                ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID            
            LEFT JOIN DepartmentMaster DM WITH (NOLOCK)             
                ON DM.DepartmentID = RM.DepartmentID            
            LEFT JOIN ClientMaster CM WITH (NOLOCK)             
                ON CM.ClientID = RM.ClientID            
            LEFT JOIN RequirementLocation RL WITH (NOLOCK)             
                ON RL.RequirementID = RM.RequirementID            
            LEFT JOIN AddressMaster AM WITH (NOLOCK)             
                ON RL.AddressID = AM.AddressID            
            LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)             
                ON vw_Add.AddressID = AM.AddressID            
            LEFT JOIN CategoryMaster CAT WITH (NOLOCK)             
                ON RM.CategoryID = CAT.CategoryID          
            LEFT JOIN (SELECT CompanyID, TalentChannelID FROM LinkedServerMaster WITH (NOLOCK)) Lnk         
                ON Lnk.CompanyID = T.CompanyID          
            WHERE T.CandidateID = @CandidateID            
              AND T.JobActivityTypeID = @JobActivityTypeID   
			  union all
			  SELECT CR.JobTitle as  JobTitleText      
       ,CR.Description as RequirementJobDescription       
       ,'' as RequirementDuration           
       ,'' as CategoryName      
       ,'' as JobTypeText         
       ,'' as RemoteOptionType         
       ,CR.JobCollectionID as RequirementID       
       ,'' as DepartmentName       
       ,CR.CompanyName as ClientName        
       ,CR.Location as Location         
       ,CR.CreatedDate 
	   ,'' AS JobViewedStatus  
       ,AppliedDate= sTxn.StatusDate        
       ,0 as ClientID        
       ,ApplicationStatus= DSM.StatusName    
	   ,sTxn.DirectJobStatusMasterID AS ApplicationStatusId
       ,T.JobActivityDate as LastViewdDate      
       ,IsSavedThrough = 0  
       ,IsApplyThrough  =0    
       ,T.JobActivityDate as ViewDate      
       ,TalentChannelID =0   
	FROM CandidateRequirementActivityTxn T WITH (NOLOCK)    
	inner join CandidateJobCollectionTxn CR WITH(NOLOCK)    
   ON CR.JobCollectionID=T.JobCollectionID     
    AND CR.CandidateID=@CandidateID    
  LEFT JOIN (SELECT CandidateJobCollectionTxnID,MAX(CandidateJobCollectionStatusTxnID) as CandidateJobCollectionStatusTxnID    
   FROM CandidateJobCollectionStatusTxn  WITH(NOLOCK)    
   GROUP BY CandidateJobCollectionTxnID)CurrentStatus    
  ON CurrentStatus.CandidateJobCollectionTxnID=CR.CandidateJobCollectionTxnID    
  LEFT JOIN CandidateJobCollectionStatusTxn sTxn WITH(NOLOCK)    
   ON sTxn.CandidateJobCollectionStatusTxnID=CurrentStatus.CandidateJobCollectionStatusTxnID    
  LEFT JOIN DirectJobStatusMaster DSM WITH(NOLOCK)    
   ON DSM.DirectJobStatusMasterID=sTxn.DirectJobStatusMasterID  
    WHERE T.CandidateID = @CandidateID            
              AND T.JobActivityTypeID = @JobActivityTypeID   
            --ORDER BY RM.CreatedDate DESC, RM.RequirementID DESC  -- more deterministic order            
            --OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY;        
        END        
		
		select *,COUNT(0) OVER () AS TotalCount             from #TempJobs
            ORDER BY CreatedDate DESC, RequirementID DESC  -- more deterministic order          
            OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY;     
			DROP Table #TempJobs
        END      
    END TRY      
    BEGIN CATCH      
        EXEC uspErrorHandling;      
    END CATCH;      
END

GO

