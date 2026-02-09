CREATE PROCEDURE [Beta_usp_GetAll_EmailToVendor]
/*  
Author:  Sweta Rana  
Created ON. :26/08/2015  
Description : EMAIL TO VENDOR OUTBOX LISTING   
Parameter : 
	Exec Beta_usp_GetAll_EmailToVendor @PageNo = 1,  
						   @PageSize  = 20,  
                           @VendorID  = 1027 , 
						   @CompanyID=1,
						   @SearchString=NULL
 will return mail from all vendors  
*/  
    @PageNo INT=1,  
 @PageSize INT=20 ,           
    @VendorID INT=0 ,
	@CompanyID TinyInt=1,
	@SearchString varchar(2000)=NULL
AS  
BEGIN TRY  
  SET NOCOUNT ON  
    
  DECLARE @firstRecord INT  
    
  SET @firstRecord = (@PageNo - 1) * @PageSize    
  IF(@SearchString IS NULL
			OR @SearchString = '')
			 BEGIN
				SET @SearchString = '""';
			 END;
  
  Select ETV.EmailToVendorID  
    ,ETV.EmailSubject  
		,FORMAT(ETV.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
    ,FM.Email as EmailFrom
    ,UM.DisplayUserName  
    ,RM.RequirementCode  
    ,COUNT(ETV.EmailToVendorID) OVER () AS TotalCount 
	, IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM EmailToVendorAttachment ETVA WITH (NOLOCK)
				WHERE ETVA.EmailToVendorID = ETV.EmailToVendorID) > 0 THEN 1 ELSE 0 END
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
	AND ETV.CompanyID=@CompanyID 
	AND((@SearchString <> '""'
                                   AND (CONTAINS((ETV.EmailSubject,
                                                  ETV.EmailBody), @SearchString)          
                                        OR CONTAINS((RM.RequirementCode), @SearchString) OR FM.Email=@SearchString) OR ((@SearchString = '""') AND (1 = 1))))
    
 ORDER BY etv.EmailSentDate  desc  
 OFFSET @firstRecord Rows   
 Fetch first @PageSize rows only OPTION (RECOMPILE);  
      
END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;

GO

