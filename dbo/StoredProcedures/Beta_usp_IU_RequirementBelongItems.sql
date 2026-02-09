CREATE PROCEDURE [Beta_usp_IU_RequirementBelongItems]     
-- =============================================      
 -- Author  : Kruti Tur      
 -- Create date : 27/03/2024      
 -- Parameters : [Beta_usp_IU_RequirementBelongItems] 1,1,1,1      
-- =============================================      
-- Add the parameters for the stored procedure here        
@OfferAcceptedID INT=0      
,@RequirementID INT=0      
,@CompanyID TINYINT=NULL      
,@CreatedBy INT=NULL      
,@KeyPairType KeyPairType READONLY      
      
AS      
BEGIN      
 BEGIN TRY      
 -- SET NOCOUNT ON added to prevent extra result sets from      
       
 SET NOCOUNT ON;      
 DECLARE @ID INT=0      
       
 IF @CompanyID=0      
  BEGIN      
   SET @CompanyID=1      
  END      
 IF(@CreatedBy=0 OR @CreatedBy IS NULL)      
  BEGIN       
   SET @CreatedBy=55      
  END      
      
 IF(@RequirementID>0)       
  BEGIN      
   UPDATE RequirementBelongItemTxn  SET KeyValue=act.KeyValue      
   FROM RequirementBelongItemTxn     
   INNER JOIN @KeyPairType act  on act.KeyText=RequirementBelongItemTxn.KeyText     
   WHERE RequirementBelongItemTxn.CompanyID=@CompanyID       
   AND RequirementBelongItemTxn.RequirementID=@RequirementID      
         
      
   INSERT INTO [dbo].RequirementBelongItemTxn(RequirementID,KeyText,KeyValue,CreatedBy,CreatedDate,CompanyID)      
   SELECT @RequirementID,s.KeyText,s.KeyValue,@CreatedBy,GETDATE(),@CompanyID      
   FROM @KeyPairType s where s.KeyText NOT IN(SELECT KeyText FROM RequirementBelongItemTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID)
         
         
   select 1      
 END       
 else      
  begin      
   select 0      
  end      
 END TRY             
 BEGIN CATCH      
  EXEC dbo.uspErrorHandling       
 END CATCH;      
END

GO

