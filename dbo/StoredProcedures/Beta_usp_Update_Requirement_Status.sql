
  
  
  
  
CREATE PROCEDURE [Beta_usp_Update_Requirement_Status]   
/*  
Author  : HARESH KYADA.  
Description : Updtae requirement Status   
Parameter : exec [usp_Update_Requirement_Status]  @StatusID = 0,  
    @RequirementIDs = NULL   
  
  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.    UpdatedDate     UpdatedBy			Description  
1.		 10-Aug-2023	 Sweta Rana			Entry to RequirementStatusCommentTxn
2.		 02-May-2024	 Shailesh Desai     Update RequirementCloseStatusID AND Comment when Change status of Requirement From Requirement Listing Page.
      
*/  
(  
 @CompanyID TINYINT=0  
 ,@StatusID INT = 0  
 ,@RequirementIDs VARCHAR(MAX) = NULL  
 ,@UserID INT=0 
 ,@StatusComment VARCHAR(1000) = NULL  
 ,@RequirementCloseStatusID INT = 0
 ,@RequirementDecinedStatusID INT = 0
)  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  DECLARE @tblReqID TABLE(rowId INT,RID INT)  
    
  INSERT INTO @tblReqID   
  SELECT * FROM DelimitedSplit8K(@RequirementIDs, ',')  
    
  UPDATE RequirementStatusTxn  
   SET StatusID=@StatusID   
  FROM @tblReqID a WHERE RequirementID=a.RID  
  
  /*------------------Add Entry to RequirementStatusCommenttxn----------------------*/  
  --Added By Sweta Rana 10 Aug 2023  
  Declare @Id int  
  	IF @RequirementDecinedStatusID = 0 
	BEGIN
		SET @RequirementDecinedStatusID = NULL 
	END 

  While (Select Count(*) From @tblReqID Where RID <> 0) > 0  
  Begin  
      

   Select Top 1 @Id = RID From @tblReqID   
  
		UPDATE RequirementMaster 
		SET ReasonForDeclinationID = @RequirementDecinedStatusID
		WHERE RequirementID = @Id

	  UPDATE RequirementMaster 
	  SET RequirementCloseStatusID = @RequirementCloseStatusID
	  WHERE RequirementID = @Id


   INSERT INTO RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
   Values (@Id,@StatusID,@StatusComment,1,@UserID,GETDATE())  
  
   DELETE FROM @tblReqID WHERE RID=@Id  
  
  End  
  /*-------------------END------------------------------------------------------*/  
  
 SELECT 1 as SUCCESS  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
 SELECT 0 AS SUCCESS  
  END CATCH;  
END

GO

