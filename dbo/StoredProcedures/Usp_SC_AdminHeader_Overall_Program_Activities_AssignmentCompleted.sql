
    
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_AssignmentCompleted]     
/*    
============================================================================================  
 Author       : Haresh Kyada    
 Created On   : 23-Feb-2025    
 Description  : AdminHeader - AdminHeader Concluded details    
============================================================================================  
  
 Change History:  
 -------------------------------------------------------------------------------------------  
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |  
 |------|-------------|---------------|-----------------------------------------------------|  
 | 1    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |  
 Pfizer ClientID Logic:  
   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
   3. Else (for other clients), allow all (1 = 1).  
   4. Ensure RM.ClientID = @ClientID always.  
  */
--DECLARE    
@LocationID VARCHAR(1000) = NULL,    
@StartDate DATETIME= NULL, --'01/01/2021',    
@EndDate DATETIME= NULL, --'12/31/2021',    
@CompanyID INT= 0,    
@ClientID INT= 0,    
@RequirementID INT=0,    
@DepartmentID INT=0    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
       DECLARE @PfizerID INT=0    
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	

   DECLARE @tmpLocation TABLE(LocationID INT);    
       
   DECLARE @TotalAssignmentCompletedCount INT= 0;     
    
   IF(@StartDate IS NULL)    
    BEGIN    
     SET @StartDate=GETDATE()    
    END    
   IF(@EndDate IS NULL)    
    BEGIN    
     SET @EndDate=GETDATE()    
    END    
    
   SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)         
   SET @EndDate = DATEADD(ms, 86399997, @EndDate);    
     
            IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )        
                BEGIN        
     INSERT INTO @tmpLocation(LocationID)                    
                            SELECT CAST(Data AS INT)                    
                            FROM dbo.Split(@LocationID, ',');     
                END   
                
             IF @CompanyID = 0    
                OR @CompanyID IS NULL    
                 BEGIN    
                      SET @CompanyID = 1;    
                 END;    
   IF @ClientID > 0    
     BEGIN    
      DECLARE @CID INT = -1    
      select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID          
      SET @ClientID = @CID          
     END    
                 
             
---- Beginning of Total Assignment Completed Count (i.e. Employees where EPSM.EPSMID = 3 -- Project completed)    
                 
             SELECT @TotalAssignmentCompletedCount = COUNT(SS.CandidateID)    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID    
             WHERE EPSD.EmploymentProjectStatusMasterID IN(3)    
                AND RST.StatusID <> 10    
   AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                                 
        and  RM.ClientID = @ClientID  
    AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))    
    AND (((CAST(ISNULL(EmploymentStartDate, OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))    
     AND (CAST(ISNULL(EEDate, ISNULL(e.ModifiedDate, OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))    
    
   SELECT @TotalAssignmentCompletedCount as TotalAssignmentCompletedCount    
   SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

