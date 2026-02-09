CREATE PROCEDURE [usp_EmailToVendor]  
/*  
--Author:  NIKITA  
--Updated ON. :26/08/2015  
--Description : EMAIL TO VENDOR OUTBOX LISTING   
--Parameter : Exec usp_EmailToVendor @PageNo = 1,  
--    @PageSize  = 100,  
--    @VendorID  = 0  
-- will return mail from all vendors  
*/  
 -- Add the parameters for the stored procedure here  
    @PageNo INT=1,  
 @PageSize INT=10 ,           
    @VendorID int=0  
AS  
BEGIN TRY  
  SET NOCOUNT ON  
    
  DECLARE @firstRecord INT  
    
  SET @firstRecord = (@PageNo - 1) * @PageSize    
  
  Select ETV.EmailToVendorID  
    ,ETV.EmailSubject  
       --,ISNULL(CONVERT(VARCHAR(10), ETV.EmailSentDate, 101) + ' ' + RIGHT(CONVERT(VARCHAR, ETV.EmailSentDate, 100), 7), '') EmailSentDate  
		,FORMAT(ETV.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
    ,FM.Email  
    ,UM.DisplayUserName  
    ,RM.RequirementCode  
    ,COUNT(ETV.EmailToVendorID) OVER () AS TotalCount  
   from EmailToVendor ETV  
  LEFT OUTER JOIN EmailToVendorTxn EVTX WITH(NOLOCK)  
    ON EVTX.EmailToVendorID=ETV.EmailToVendorID  
  LEFT OUTER JOIN RequirementMaster RM WITH(NOLOCK)  
    ON RM.RequirementID=ETV.RequirementID  
  LEFT OUTER JOIN UserMaster UM WITH(NOLOCK)  
    ON UM.UserID=ETV.UserID  
  LEFT OUTER JOIN FromEmailMaster FM WITH(NOLOCK)  
    ON FM.FromEmailID=ETV.FromEmailID  
  WHERE ((EVTX.VendorID=@VendorID AND @VendorID<>0)  
    OR (@VendorID=0))  
    
 ORDER BY etv.EmailSentDate  desc  
 OFFSET @firstRecord Rows   
 Fetch first @PageSize rows only OPTION (RECOMPILE);  
      
END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;

GO

