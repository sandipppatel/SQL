CREATE PROCEDURE [usp_Service_GetEmailToClientPartner]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 19/07/2016  
-- Description : get ClientPartneremail  by Id to genrate send new requirement created  
-- Parameters : Exec [usp_Service_GetEmailToClientPartner] 24530  
-- =============================================  
-- Changed History  
-- SrNo  ChangedDate   ChangedBy    Reason for changed          Requested  
-- 1  26May2022   Sandip Patel   Update the SMTPEmail Staffing@rangam.com   
--              Email not send by SPStaffing@rangam.com     Haresh & Bhavesh  
  
-- 2  15 May 2023   Shailesh Desai   Changes Account manger Signature to  
--              Service Delivery Manager CAB ID 9333     Chirayu Patel & Krupa  
--    
-- Add the parameters for the stored procedure here   
--DECLARE   
@ClientPartnerEmailID INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @Pattern VARCHAR(250);  
             SET @Pattern = '\b[0-9]{1}[-][0-9]{3}[-][0-9]{4}([A-Z]{1})?';  
             SELECT CPM.ClientPartnerEmailID,  
                    CP.FirstName,  
                    PartnerEmail = CP.Email,  
                    --,PartnerEmail=case when CP.ClientPartnerID= 6 then 'mharibhakti@gmail.com'  
                    -- when CP.ClientPartnerID= 7 then 'mharibhakti@aol.com'  
                    -- when CP.ClientPartnerID= 10 then 'mharibhakti@yahoo.com'  
                    -- when CP.ClientPartnerID= 11  then 'mharibhakti@hotmail.com'  
                    -- when CP.ClientPartnerID= 12 then 'mharibhakti@icloud.com'  
                    -- when CP.ClientPartnerID= 13 then 'sanketmpathak@gmail.com'  
                    -- when CP.ClientPartnerID= 14 then 'sanket_pathak@yahoo.com'  
                    -- when CP.ClientPartnerID= 15 then 'sanket_pathak@aol.com'  
                    -- when CP.ClientPartnerID= 16 then 'nipulpparikh@gmail.com' end       
                    CP.IsHiringMgrIncluded,  
                    CP.IsVMSIncluded,  
                    RM.RequirementID,   
                    --,RM.RequirementCode   
                    RequirementCode = CASE  
                                          WHEN RM.ClientID IN (258,260)  
                                          THEN ISNULL(RM.ClientJobCode, REPLACE(RM.RequirementCode, 'RCI-', ''))  
                                          ELSE CASE  
                                                   WHEN RM.actualrequirement IS NULL  
                                                        OR RM.actualrequirement = ''  
                                                   THEN RM.RequirementCode  
                                                   ELSE  
              (  
               SELECT TOP 1 value  
               FROM dbo.Regexpmatches(ISNULL(RM.actualrequirement, ''), @Pattern)  
              )+' '+ISNULL(SC.SubClientDescription, '')  
                                               END  
                                      END,  
                    RequirementScopeOfWork = CASE  
                                                 WHEN CHARINDEX('SCOPE OF SERVICES', RM.RequirementJobDescription) <= 0  
                                                 THEN ISNULL(CASE  
                                                                 WHEN CHARINDEX('SCOPE OF SERVICES:', RM.ActualRequirement)+18 > 0  
                                                                 THEN CASE  
                                                                          WHEN CHARINDEX('MANDATORY SKILLS/EXPERIENCE', RM.ActualRequirement) > 0  
                                                                          THEN SUBSTRING(RM.ActualRequirement, CHARINDEX('SCOPE OF SERVICES:', RM.ActualRequirement)+18, CHARINDEX('MANDATORY SKILLS/EXPERIENCE', RM.ActualRequirement)-CHARINDEX('SCOPE OF SER
VICES:', RM.ActualRequirement)-18)+'</strong></p></td></tr>'  
                                                                      END  
                                                END, '')  
                                                 ELSE ''  
                                             END,  
                    AgencyCode = CASE  
                                     WHEN RM.ClientID IN (258,260)  
                                     THEN NULL  
                                     ELSE sc.SubClientCode  
                                 END,  
                    RM.ClientJobCode,  
                    CM.ClientAccountTypeID,       
             --,RequirementOpenDate=case when RM.RequirementOpenDate is null then '' else convert(varchar(12),RM.RequirementOpenDate,101) end  
             --,RequirementCloseTentativeDate=case when RM.RequirementCloseTentativeDate is null then '' else convert(varchar(12),RM.RequirementCloseTentativeDate,101) end  
                    RM.RequirementDuration,  
                    RM.RequirementJobDescription,  
                    SubjectLine = CASE  
                                      WHEN RM.SubjectLine IS NULL  
                                           OR RM.SubjectLine = ''  
                                      THEN RM.RequirementCode+' '+JTM.JobTitleText  
                                      ELSE RM.SubjectLine  
                                  END,  
                    JTM.JobTitleText,  
                    CM.ClientName,  
                    SM.StatusName,  
                    RequirementAddress = ISNULL(AM.Address1, '')+' '+CTM.CityName+','+STM.StateShortName+','+ZM.ZIPCode,  
                    rst.RequirementHoursPerWeek AS RequirementShiftTimingFrom,  
                    NULL AS RequirementShiftTimingTo,  
                    rst.RequirementHoursPerWeek,  
                    CONVERT(            VARCHAR(10), RM.DueDate, 101)+' '+CONVERT(VARCHAR(8), CAST(RM.DueDate AS TIME), 100) AS DueDate,  
                    AccountManagerName = SDM.DisplayUserName,  
                    CcEmail = SDM.UserEmail + ';' + ACCOUNTMANAGER.UserEmail, ----+ ';vishmayshah@rangam.com;nehalthakkar@rangam.com'          
                    VMSEmail = CCT.Email,  
             --,CcEmail=''  
             --,VMSEmail=''      
                    VMSContactNumber = CCT.ContactNumber,  
                    BillRateFromClient = CASE  
                                             WHEN RATE.BillRateFromClient < 500  
                                             THEN CAST(ROUND((RATE.BillRateFromClient - (CASE  
                                                                                             WHEN CP.ServiceFeeType = 1  
                                                                                             THEN CP.ServiceFee  
                                                                                             WHEN CP.ServiceFeeType = 2  
                                                                                             THEN CASE  
                                                                                                      WHEN cp.ServiceFee > 1  
                                                                                                      THEN((RATE.BillRateFromClient * cp.ServiceFee) / 100)  
                                                                                                      ELSE cp.ServiceFee  
                                                                                                  END  
                                                                                             ELSE 0  
                                                                                         END)), 2) AS DECIMAL(5, 2))  
                                             ELSE RATE.BillRateFromClient  
                                         END,  
                    PTM.PayRateTypeText,  
                    fm.Email AS SMTPEMail,  
                    fm.Password AS SMTPPassword,  
                    fm.UserName AS SMTPUserName,  
                    csm.ServerName,  
                    csm.Port,  
         csm.IsSMTPOrPOP3,  
                    csm.IsSSLRequired,  
     'shaileshd@rangam.com;swetarana@rangam.com' as BccEmail,  
                    DisplayName = 'Rangam Consultants Inc.',  
                    Extension = CASE  
                                    WHEN SDM.Extension = '0'  
                                    THEN ''  
                                    ELSE SDM.Extension  
                                END  
             FROM ClientPartnerEmail CPM WITH (NOLOCK)  
                  INNER JOIN ClientPartner CP WITH (NOLOCK) ON CP.ClientPartnerID = CPM.ClientPartnerID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON CPM.requirementID = RM.RequirementID  
                  LEFT JOIN RequirementSubClientTxn RSC WITH (NOLOCK) ON RSC.requirementID = RM.RequirementID  
                  LEFT JOIN SubClient SC WITH (NOLOCK) ON SC.SubClientID = RSC.SubClientID  
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
                  LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
                  LEFT JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID  
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID  
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID  
                  LEFT JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
                  LEFT JOIN RequirementStatusTxn RSTXN WITH (NOLOCK) ON RSTXN.RequirementID = RM.RequirementID  
                  LEFT JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RSTXN.StatusID  
                  LEFT JOIN RequirementUserTxn UTXN WITH (NOLOCK) ON UTXN.RequirementID = RM.RequirementID  
                  LEFT JOIN RequirementVMSManager VMS WITH (NOLOCK) ON VMS.RequirementID = RM.RequirementID  
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = VMS.ClientContactTxnID  
                  LEFT JOIN RequirementRate RATE WITH (NOLOCK) ON RATE.RequirementID = RM.RequirementID  
                  LEFT JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON PTM.PayRateTypeID = RATE.PayRateTypeID  
                  LEFT JOIN UserMaster ACCOUNTMANAGER WITH (NOLOCK) ON ACCOUNTMANAGER.UserID = UTXN.AccountManager  
      LEFT JOIN UserMaster SDM WITH (NOLOCK) ON SDM.UserID = UTXN.SDMID  
                  LEFT JOIN FromEmailMaster FM ON FM.FromEmailid  = 1  ---FM.UserID = ACCOUNTMANAGER.UserID  
                  INNER JOIN CompanyServerMaster csm ON csm.CompanyServerID = fm.CompanyServerID  
                                                        AND fm.IsActive = 1  
             WHERE ClientPartnerEmailID = @ClientPartnerEmailID  
                   AND CP.IsActive = 1  
                   AND IsMailSent = 0;  
             SELECT ClientHiringManagerName,  
                    Email  
             FROM ClientHiringManagerMaster WITH (NOLOCK)  
             WHERE ClientHiringManagerID IN  
             (  
                 SELECT ClientHiringManagerID  
                 FROM RequirementHiringManagerTxn WITH (NOLOCK)  
                 WHERE RequirementID IN  
                 (  
                     SELECT RequirementID  
                     FROM ClientPartnerEmail WITH (NOLOCK)  
                     WHERE ClientPartnerEmailID = @ClientPartnerEmailID  
                 )  
             );  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

