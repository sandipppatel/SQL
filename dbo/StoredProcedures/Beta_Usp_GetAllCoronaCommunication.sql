CREATE PROCEDURE [Beta_Usp_GetAllCoronaCommunication]

/*
	Author		:	Shailesh Desai
	Created date:	24-MARCH-2020
	Description :	Get All Corona Communication For Rangam Cares.....
 	Parameters	:	Exec [Beta_Usp_GetAllCoronaCommunication] 2,0,1
	
*/

--Declare
@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 
	
             --SELECT  CC.ClientID
             --,CC.CommunicationSubject
             --,CC.CommunicationMessage
             --,CC.IsClientRequest
             --,CC.EmailReceivedDate
             --,CC.EmailSentDate
             --,CASE WHEN CC.IsClientRequest = 1 THEN 'YES' ELSE 'NO' END AS ClientRequest
             --,DATEDIFF(DAY,CC.EmailReceivedDate,CC.EmailSentDate) AS NoofDays
             --,CC.IsActive
             --,Count(1)Over() as TotalCount
             --FROM CoronaCommunication CC WITH(NOLOCK)
             --WHERE CC.CompanyID=@CompanyID
             --ORDER BY CC.EmailSentDate DESC				

             ;WITH TTT
                  AS (SELECT CoronaCommunicationID,
                             x.Data clientId, -- cm.ClientID, 
                             CASE
                                 WHEN X.DATA = 0
                                 THEN 'ALL'
                                 ELSE CM.ClientName
                             END ClientName
                      FROM CoronaCommunication CC WITH (NOLOCK)
                           CROSS APPLY dbo.Split(cc.ClientID, ',') X LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = x.Data)
                  SELECT(STUFF(
                              (
                                  SELECT ','+LTRIM(STR(ClientId))
                                  FROM TTT
                                  WHERE cc.CoronaCommunicationID = TTT.CoronaCommunicationID
                                  FOR XML PATH('')
                              ), 1, 1, '')) ClientID,
                        (STUFF(
                              (
                                  SELECT ','+LTRIM(ClientName)
                                  FROM TTT
                                  WHERE cc.CoronaCommunicationID = TTT.CoronaCommunicationID
                                  FOR XML PATH('')
                              ), 1, 1, '')) ClientName,
                        CC.CommunicationSubject,
                        --CC.CommunicationMessage,
						REPLACE(REPLACE(REPLACE(REPLACE([dbo].[udf_StripHTML](CC.CommunicationMessage),'&amp;',''),'&nbsp;',''),'\r\n',''),'&rsquo;','''')  AS CommunicationMessage,
                        CC.EmailReceivedDate
						,CC.EmailSentDate
						,CASE WHEN CC.IsClientRequest = 1 THEN 'YES' ELSE 'NO' END AS ClientRequest,						
                        DATEDIFF(DAY, CC.EmailReceivedDate, CC.EmailSentDate) AS NoofDays,
                        CC.IsActive,
                        COUNT(1) OVER() AS TotalCount
                  FROM CoronaCommunication CC WITH (NOLOCK)
                  WHERE CC.CompanyID = @CompanyID
                  ORDER BY CC.EmailSentDate DESC;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

