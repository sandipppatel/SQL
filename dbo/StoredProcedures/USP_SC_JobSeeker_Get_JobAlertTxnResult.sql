

CREATE PROCEDURE [dbo].[USP_SC_JobSeeker_Get_JobAlertTxnResult] 
-- -- =============================================   
-- /*   
-- Author   : Namira Mujawar  
-- Created date :  02 June 2025   
-- Description  : JobAlert Frontend table  
-- Parameter  : EXEC [USP_SC_JobSeeker_Get_JobAlertTxnResult] @JobAlertId = 23, @CandidateId = 2788944    
-- */
-- ============================================= 
 --Cahnge History 
--Sr.No        Name             Date                Reason                      Cahnge 
-- 1)     Sunil Jadhav        09 June 2025         CAB -11581              Replaced JobAlertMAsterID with CandidateJobAlertID
-- 2)     Sunil Jadhav        31 DEC 2025          CAB 12292               Added DE jobs in result --CAB 12292
-- -- =============================================   
    @JobAlertId INT = 0,      
    @CandidateId INT = 0,      
    @PageNo INT = 1,      
    @PageSize INT = 10    
AS
BEGIN  
BEGIN TRY
    SET NOCOUNT ON;     

DECLARE @TARequirementIDS VARCHAR (MAX)=(
                       SELECT  STRING_AGG(CAST(RequirementID AS VARCHAR(20)), ',')  
                        FROM JobAlertTxn JTJ WITH (NOLOCK) 
                        WHERE RequirementSourceID <> 3 OR RequirementSourceID IS NULL
						    AND CandidateJobAlertID = @JobAlertId);

IF OBJECT_ID('tempdb..#TARequirements') IS NOT NULL
        DROP TABLE #TARequirements;

CREATE TABLE #TARequirements (ID INT IDENTITY (1,1) PRIMARY KEY ,
	JobTitleText VARCHAR (350),
	JobTypeText VARCHAR (120),
	RemoteOptionType NVARCHAR (100),
	RequirementDuration VARCHAR (120),
	RequirementID INT ,
	DepartmentName VARCHAR (250),
	ClientName VARCHAR (500),
	Location NVARCHAR (600),
	CreatedDate DATETIME ,
	ClientID INT ,           
	TalentChannelID INT 
	)

      INSERT INTO #TARequirements(JobTitleText, JobTypeText,RemoteOptionType,RequirementDuration,RequirementID,
								  DepartmentName,ClientName,Location,CreatedDate,ClientID,           
								  TalentChannelID)
           SELECT 
            JT.JobTitleText,
            JTM.JobTypeText,
            OTM.DisplayCaption AS RemoteOptionType,
            RM.RequirementDuration,
            RM.RequirementID,
            DM.DepartmentName,
            CM.ClientName,
            vw_Add.BaseAddress AS Location,
            RM.CreatedDate,
            CM.ClientID,           
            linked.TalentChannelID
        FROM [dbo].RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
        LEFT JOIN [dbo].JobTitleMaster JT WITH (NOLOCK) 
                ON JT.JobTitleID = RM.JobTitleID      
        LEFT JOIN [dbo].JobTypeMaster JTM WITH (NOLOCK) 
                ON JTM.JobTypeID = RM.JobTypeID      
        LEFT JOIN [dbo].RemoteOptionTypeMaster OTM WITH (NOLOCK) 
                ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID      
        LEFT JOIN [dbo].DepartmentMaster DM WITH (NOLOCK) 
                ON DM.DepartmentID = RM.DepartmentID      
        LEFT JOIN [dbo].ClientMaster CM WITH (NOLOCK) 
                ON CM.ClientID = RM.ClientID      
        LEFT JOIN [dbo].RequirementLocation RL WITH (NOLOCK) 
                ON RL.RequirementID = RM.RequirementID      
        LEFT JOIN [dbo].AddressMaster AM WITH (NOLOCK) 
                ON RL.AddressID = AM.AddressID      
        LEFT JOIN [dbo].vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
                ON vw_Add.AddressID = AM.AddressID 
        LEFT JOIN [dbo].LinkedServerMaster linked WITH (NOLOCK) 
                ON linked.CompanyID = RM.CompanyID
        WHERE RM.RequirementID IN (Select VALUE FROM STRING_SPLIT (@TARequirementIDS,','))
		AND RST.StatusID IN (1,6,10,11)


    IF OBJECT_ID('tempdb..#JobAlerts') IS NOT NULL
        DROP TABLE #JobAlerts;

    CREATE TABLE #JobAlerts
    (
        ID INT IDENTITY(1,1) PRIMARY KEY,
        JobTitleText VARCHAR(500),
        JobTypeText VARCHAR(500),
        RemoteOptionType VARCHAR(500),
        RequirementDuration VARCHAR(500),
        RequirementID INT,
        DepartmentName VARCHAR(500),
        ClientName VARCHAR(500),
        Location VARCHAR(500),
        CreatedDate DATETIME,
        ClientID INT,
        ViewDate DATETIME,
        TalentChannelID INT,
        Score NUMERIC(5,2),
        JobAlertMatchedDate DATETIME
    );

    -----------------------------------------
    -- FIRST INSERT (TALENTARBOR REQUIREMENTS)
    -----------------------------------------
    WITH CTE_JobAlerts AS
    (
        SELECT 
            TA.JobTitleText,
            TA.JobTypeText,
            TA.RemoteOptionType,
            TA.RequirementDuration,
            TA.RequirementID,
            TA.DepartmentName,
            TA.ClientName,
            TA.Location,
            TA.CreatedDate,
            TA.ClientID,
            JTJ.Score,
            JTJ.CreatedDate AS JobAlertMatchedDate,
            (
                SELECT TOP 1 JobActivityDate
                FROM CandidateRequirementActivityTxn RA
                WHERE RA.CandidateID = @CandidateId
                  AND RA.RequirementID = TA.RequirementID
				  AND JTJ.RequirementSourceID <> 3
                ORDER BY JobActivityDate DESC
            ) AS ViewDate,
            TA.TalentChannelID
        FROM JobAlertTxn JTJ WITH (NOLOCK)
        INNER JOIN #TARequirements TA ON JTJ.RequirementID=TA.RequirementID
        WHERE JTJ.CandidateJobAlertID = @JobAlertId
    )
    INSERT INTO #JobAlerts
    (
        JobTitleText, JobTypeText, RemoteOptionType, RequirementDuration,
        RequirementID, DepartmentName, ClientName, Location, CreatedDate,
        ClientID, ViewDate, TalentChannelID, Score, JobAlertMatchedDate
    )
    SELECT 
        JobTitleText, JobTypeText, RemoteOptionType, RequirementDuration,
        RequirementID, DepartmentName, ClientName, Location, CreatedDate,
        ClientID, ViewDate, TalentChannelID, Score, JobAlertMatchedDate
    FROM CTE_JobAlerts;


    -----------------------------------------
    -- SECOND INSERT (JOB COLLECTION / ZIP-CODE SOURCE)
    -----------------------------------------
DECLARE @JCRequirementIDS VARCHAR (MAX)=(
                       SELECT  STRING_AGG(CAST(RequirementID AS VARCHAR(20)), ',') 
                        FROM JobAlertTxn JTJ WITH (NOLOCK) 
                        WHERE RequirementSourceID =3
						    AND CandidateJobAlertID = @JobAlertId);

IF OBJECT_ID('tempdb..#JCRequirements') IS NOT NULL
        DROP TABLE #JCRequirements;

CREATE TABLE #JCRequirements (ID INT IDENTITY (1,1) PRIMARY KEY ,
	JobTitleText VARCHAR (200),
	JobTypeText VARCHAR (120),
	RemoteOptionType NVARCHAR (100),
	RequirementDuration VARCHAR (120),
	RequirementID INT ,
	DepartmentName VARCHAR (250),
	ClientName VARCHAR (500),
	Location NVARCHAR (600),
	CreatedDate DATETIME ,
	ClientID INT ,           
	TalentChannelID INT 
	)
  
  
  IF @JCRequirementIDS IS NOT NULL OR @JCRequirementIDS <>''
  BEGIN
      INSERT INTO #JCRequirements(JobTitleText, JobTypeText,RemoteOptionType,RequirementDuration,RequirementID,
								  DepartmentName,ClientName,Location,CreatedDate,ClientID,           
								  TalentChannelID)
     EXEC [DBO].[USP_SC_JobSeeker_Get_JobAlertJobCollectionResult] @JCRequirementIDS=@JCRequirementIDS
  END                    
             
;
WITH CTE2 AS
    (SELECT 
            JC.JobTitleText,
            NULL AS JobTypeText,
            NULL AS RemoteOptionType,
            NULL AS RequirementDuration,
            JC.RequirementID ,
            NULL AS DepartmentName,
            JC.ClientName,
            JC.Location,
            JC.CreatedDate,
            JC.ClientID,
            JTJ.Score,
            JTJ.CreatedDate AS JobAlertMatchedDate,
            (
                SELECT TOP 1 JobActivityDate
                FROM CandidateRequirementActivityTxn RA
                WHERE RA.CandidateID = @CandidateId
                  AND RA.RequirementID = JC.RequirementID
                  AND JTJ.RequirementSourceID = 3
                ORDER BY JobActivityDate DESC      
            ) AS ViewDate,
            0 AS TalentChannelID--DE Jobs 
        FROM JobAlertTxn JTJ WITH (NOLOCK)
        INNER JOIN CandidateJobAlert CJA ON JTJ.CandidateJobAlertID = CJA.CandidateJobAlertID
        INNER JOIN #JCRequirements JC ON JTJ.RequirementID=JC.RequirementID AND JTJ.RequirementSourceID=3
        WHERE JTJ.CandidateJobAlertID = @JobAlertId
    )
    INSERT INTO #JobAlerts
    (
        JobTitleText, JobTypeText, RemoteOptionType, RequirementDuration,
        RequirementID, DepartmentName, ClientName, Location, CreatedDate,
        ClientID, ViewDate, TalentChannelID, Score, JobAlertMatchedDate
    )
    SELECT 
        JobTitleText, JobTypeText, RemoteOptionType, RequirementDuration,
        RequirementID, DepartmentName,ClientName, Location, CreatedDate,
        ClientID, ViewDate, TalentChannelID, Score, JobAlertMatchedDate
    FROM CTE2;


    -----------------------------------------
    -- FINAL PAGED RESULT WITH TOTAL COUNT
    -----------------------------------------
    SELECT 
        A.JobTitleText,
        A.JobTypeText,
        A.RemoteOptionType,
        A.RequirementDuration,
        A.RequirementID,
        A.DepartmentName,
        A.ClientName,
        A.Location,
        A.CreatedDate,
        A.ClientID,
        A.ViewDate,
        A.TalentChannelID,
        A.Score,
        A.JobAlertMatchedDate,
        T.TotalCount
    FROM #JobAlerts A
    CROSS JOIN (SELECT COUNT(*) AS TotalCount FROM #JobAlerts) T
    WHERE A.ID BETWEEN ((@PageNo - 1) * @PageSize + 1)
                    AND (@PageNo * @PageSize)
    ORDER BY A.ID;

END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

