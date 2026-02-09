CREATE PROCEDURE [dbo].[usp_Assessment]   
/*  
Author  : Nehal  
Updated On : 19/08/2015  
Description : Requirement Wise Candidate Assessment Details...   
Parameters : Exec [usp_Assessment] '', '', 0,1  
--Test Repl  
*/  
--change history   
--Date   auther  desc  
--24/05/2017 Haresh  boolean search order by same as assign candidate in assessment  
(  
  @RequirementIDs VARCHAR(max) = NULL  
 ,@CandidateIDs VARCHAR(max) = NULL  
 ,@UserID INT=0  
 ,@AccountType int=1   
 ,@PriorityID int  = 0
 )  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  --set @ContractTypeIDs=SUBSTRING(@ContractTypeIDs,0,len(@ContractTypeIDs))  
    
  --DECLARE tblReturn TABLE (  
  -- rowId int identity(1,1)  
  -- ,CandidateID INT  
  -- ,RequirementID INT  
  -- ,UserID int  
  -- )  
  
  --CREATE TABLE   
  --  #tblReturn (  
  --     rowId INT IDENTITY(1,1)  
  --     ,CandidateID INT  
  --     ,RequirementID INT  
  --     ,UserID INT  
  --     )  
    
  DECLARE @minReq INT  
  DECLARE @maxReq INT  
  DECLARE @minCan INT  
  DECLARE @maxCan INT  
  DECLARE @RequirementID INT  
  DECLARE @CandidateID INT=0  
  DECLARE @SelectionID INT  
  Declare @ClientCoolingOffPeriod int  
  Declare @EndDate datetime  
  Declare @Clientid int
  Declare @CompanyID int = 0; 
  
  
  /* Create Temp Table for Requirement IDs. */   
  DECLARE @tblRequirement   
    TABLE (  
      rowId INT  
      ,RequirementID INT  
       )  
  
  INSERT INTO @tblRequirement  
  SELECT *   
   FROM DelimitedSplit8K(@RequirementIDs, ',')where Item<>0  
  
  /* Create Temp Table for Candidate IDs. */   
  DECLARE @tblCandidate   
    TABLE (  
      rowId INT  
      ,CandidateID INT  
       )  
  
  INSERT INTO @tblCandidate  
  SELECT *   
  FROM DelimitedSplit8K(@CandidateIDs, ',') where Item<>0   
  
  --DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE   
  
  DELETE FROM @tblCandidate WHERE CandidateID IN(  
   SELECT CandidateID FROM  vw_FlagCandidateList)  
  
  
  /* SET  Value of Records of Temp Table for Requirement IDs. */   
  SELECT @minReq = 1, @maxReq = COUNT(rowid)  
  FROM @tblRequirement  
  
  
  /* SET  Value of Records of Temp Table for Candidate IDs. */   
  SELECT @minCan = 1, @maxCan = COUNT(rowid)  
  FROM @tblCandidate  
  
    
  
  WHILE (@minReq <= @maxReq)  
  BEGIN  
   SELECT @RequirementID = RequirementID  
    FROM @tblRequirement  
    WHERE rowId = @minReq  
    
   /* Get Requirement's client and its cooling period. */  
   SELECT top 1 @ClientCoolingOffPeriod=cm.CoolingOffPeriod  
     ,@Clientid=cm.ClientID, @CompanyID = RM.CompanyID 
    FROM RequirementMaster rm  WITH (NOLOCK)   
     INNER JOIN ClientMaster cm  WITH (NOLOCK) on rm.ClientID=cm.ClientID   
    WHERE rm.RequirementID=@RequirementID and cm.CoolingOffPeriod is not null  
          
   /* Get Candidate and insert inselection */  
   WHILE (@maxCan >= @minCan  )  
    BEGIN  
     SELECT @CandidateID = CandidateID  
     FROM @tblCandidate  
     WHERE rowId = @maxCan  
       
     IF(@CandidateID<>0)  
      BEGIN  
       /* get candidate not rehireable. */  
       IF(NOT EXISTS(SELECT 1   
         FROM CandidateNotRehireableTxn t WITH (NOLOCK)   
          INNER JOIN RequirementMaster r WITH (NOLOCK) ON t.ClientID = r.ClientID   
          INNER JOIN CandidateNotRehireable c WITH (NOLOCK) ON c.CandidateNotRehireableID = t.CandidateNotRehireableID    
         WHERE RequirementID = @RequirementID   
           AND CandidateID = @CandidateID))  
        BEGIN  
      
       /* get enddate for candidate for given requirment's client. */  
         Select @EndDate = MAX(ee.EmploymentExpectedEndDate)  
         FROM EmploymentEnd ee WITH (NOLOCK)  
         inner join EmploymentOfferAcceptedTXN eot WITH (NOLOCK)  On ee.EmploymentOATXNID = eot.EmploymentOATXNID  
         inner join OfferAcceptedTXN otxn WITH (NOLOCK)  On otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID  
         inner join MultipleSelection ms WITH (NOLOCK)  On ms.MultipleSelectionID = otxn.MultipleSelectionID  
         inner join Selection s WITH (NOLOCK)  On s.SelectionID = ms.SelectionID  
         inner join RequirementMaster rm WITH (NOLOCK)  On rm.RequirementID = s.RequirementID  
         Where CandidateID = @CandidateID and rm.ClientID =@Clientid  
         GROUP BY EE.EmploymentOATXNID,EE.ModifiedDate  
        /*  check cooling period,enddate for client */      
         IF( @EndDate IS NULL OR  DATEADD(month,isNull(@ClientCoolingOffPeriod,0),@EndDate)<=getdate())  
          BEGIN  
           IF(NOT EXISTS(SELECT 1 FROM Selection WITH (NOLOCK)   
               WHERE RequirementID=@RequirementID   
               AND CandidateID=@CandidateID))  
            BEGIN  
             BEGIN TRANSACTION  
             --Selection   
             INSERT INTO Selection(CandidateID,PriorityID,RequirementID,SelectionDate,CompanyID)  
              VALUES (@CandidateID,@PriorityID,@RequirementID,GETDATE(),@CompanyID)  
              
             --SingleSelection   
             SELECT @SelectionID=scope_identity()  
             INSERT INTO SingleSelection (SelectionID,ActionID,CompanyID)  
             VALUES (@SelectionID,1,@CompanyID)        
              
             --MultipleSelection   
             INSERT INTO MultipleSelection(ActionTaken,ActionTakenDate,UserID,SelectionID,CompanyID)  
             VALUES (1,GETDATE(),@UserID,@SelectionID,@CompanyID)  
               
             EXEC [dbo].[Usp_IU_SelectionUserLogTxn]  
                                                                  @SelectionID,  
                                                                  @UserID,  
                                                                  1  
                          
             COMMIT TRANSACTION  
            END  
          END  
        END  
      END  
     SET @CandidateID=0  
     SET @maxCan = @maxCan - 1       
    END  
   SET @minReq = @minReq + 1  
  END  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
  ROLLBACK TRAN;  
 END CATCH;  
END

GO

