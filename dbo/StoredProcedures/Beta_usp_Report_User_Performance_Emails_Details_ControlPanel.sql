


CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_Emails_Details_ControlPanel]
----Author		: Sunil Jadhav
----Created On	: 11-03-2025
----Decription	: Summary Report of TR Performance Emails detials. 
----Parameters	: Exec [dbo].[Beta_usp_Report_User_Performance_Emails_Details_ControlPanel] @CompanyID  = 1  
@CompanyID TINYINT         = 1 
AS
BEGIN  
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		SET NOCOUNT ON;
		DECLARE    
		@Active    BIT             = 1,      
		@StartDate DATETIME        = NULL,--'2025-01-01', -- '2023-03-07',      
		@EndDate   DATETIME        = NULL,--'2025-01-31', -- '2023-03-07',      
		--@UserIDs   varchar(500)    = NULL,--'2030', --'432,1441',       
		@LogInUserID INT           = 55  
    
          
   DECLARE @Inhouse INT =0      
   DECLARE @InHouseClientID INT=110      
        
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
    inner join UserPermission UM WITH(NOLOCK)      
     ON UM.PermissionID=P.PermissionID       
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
       
			IF @StartDate IS NULL      
                 BEGIN      
                     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()));      
                 END;      
            
             IF @EndDate IS NULL      
                 BEGIN      
                     SET @EndDate = GETDATE();      
                 END      
                
            SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)         
         
            SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))      
      
   ;WITH USERLIST AS(
	  SELECT DISTINCT um.UserID  , Um.DisplayUserName
	  ,uct.CompanyID
	  FROM UserMaster UM WITH (NOLOCK) 
	  LEFT JOIN (SELECT userID,uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)  
						WHERE CompanyID=@CompanyID  
						GROUP BY userID,CompanyID) uct ON uct.UserID=um.UserID  
	  WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))  
		AND UM.RoleID IN (8,35,36,13,14,28,12)  
    )SELECT ETC.UserID , DisplayUserName,  
				         CAST (ETC.EmailSentDate AS DATE) EmailSentDate,
						 Count(1) as NumberOfEmailSentToCandidates,
						 ETC.RequirementID,
						 RM.RequirementCode 
        FROM EmailToCandidate etc WITH (NOLOCK)      
          INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID      
          LEFT JOIN RequirementMaster RM WITH(NOLOCK)ON rm.RequirementID=etc.RequirementID   
		  LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=EXTX.CandidateID 
				   INNER JOIN USERLIST ON ETC.UserID = USERLIST.UserID
        WHERE etc.CompanyID = @CompanyID      
                       AND etc.RequirementID IS NOT NULL      
                       AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate      
                 Group by ETC.UserID , DisplayUserName,  
				         CAST (ETC.EmailSentDate AS DATE) ,
						 ETC.RequirementID,
						 RM.RequirementCode 
		--UNION 

		--SELECT distinct ETC.EmailToCandidateID, 
		--		         CAST (ETC.EmailSentDate AS DATE),
		--				 ETC.EmailSubject,
		--				 ETC.RequirementID,
		--				 RM.RequirementCode,
		--				 EXTX.CandidateID,
		--				 CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') ,
  --                       ETC.UserID      
  --      FROM ArchiveDBData.SourcePros.EmailToCandidate etc WITH (NOLOCK)      
		--	INNER JOIN ArchiveDBData.SourcePros.EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID      
		--	LEFT JOIN RequirementMaster RM WITH(NOLOCK)ON rm.RequirementID=etc.RequirementID   
		--	LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=EXTX.CandidateID 
		--	INNER JOIN USERLIST ON ETC.UserID = USERLIST.UserID
  --      WHERE etc.CompanyID = @CompanyID      
  --                     AND etc.RequirementID IS NOT NULL      
  --                     AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate   
				



   		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

