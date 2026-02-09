
CREATE VIEW [dbo].[vw_ReceivedEmailAttachementSize]
as
WITH AA AS ( 
SELECT    ERM.EmailReceiveFromSvcID,    EmailReceiveFromSvcReqID, RequirementID, ERA.AttachmentName, ERA.DocumentExtension, ERM.EmailReceiveDate, datalength(ERA.AttachedDocument)/1048576.00 FileSizeInMb
FROM            dbo.EmailReceiveFromSvcRequirement ER WITH(NOLOCK) 
    INNER JOIN dbo.EmailReceiveFromSvcAttachment ERA WITH(NOLOCK) ON ER.EmailReceiveFromSvcID = ERA.EmailReceiveFromSvcID
    INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH(NOLOCK) ON ER.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
    Where ERM.EmailReceiveDate between DATEADD(M,-6,getdate()) and getdate()
)
Select 	EmailReceiveFromSvcID,    EmailReceiveFromSvcReqID, RequirementID, AttachmentName, DocumentExtension, EmailReceiveDate    
    ,FileSizeInMb, CASE WHEN FileSizeInMb > 20.00 THEN '21 to 30'
	   WHEN FileSizeInMb >= 10.00 AND FileSizeInMb <= 20.00 THEN '10 to 20'
	   WHEN FileSizeInMb >= 5.00 and FileSizeInMb < 10.00 THEN '5 to 10'
	   WHEN FileSizeInMb >= 1.00 and FileSizeInMb < 5.00 THEN '1 to 5'
	   WHEN FileSizeInMb < 1.00 THEN 'Less than 0'
	   END
	   FileSizeGroup
    FROM AA 
  --ORder  by FileSizeInMb desc

GO

