CREATE PROCEDURE [Beta_usp_GetRateUpdateNotificationDetails]      
-- ===============================================          
-- Author  : Srishti Gaur          
-- Create date : 27-Jan-2025          
-- Description : CABID:11049          
-- ================================================      
@SelectionID INT = 0      
AS      
BEGIN      
    BEGIN TRY      
        DECLARE @ResultTable TABLE (      
            SenderName NVARCHAR(255),      
            ReceiverNames NVARCHAR(MAX),      
            BillRateFromClient DECIMAL(18, 2),      
            PayRateToCandidate DECIMAL(18, 2),      
            CommentbyDirector NVARCHAR(MAX),      
   ActionDateTime DATETIME      
        );      
      
        WITH ReceiverSplit AS (      
            SELECT       
                SRNT.SenderID,      
                SRNT.BillRateFromClient,       
                SRNT.PayRateToCandidate,      
                SRNT.CommentbyDirector,      
                UM.DisplayUserName AS ReceiverName,      
    SRNT.ActionDateTime      
            FROM       
                SendRateUpdateEmailNotificationTxn SRNT WITH (NOLOCK)      
            CROSS APPLY       
                dbo.DelimitedSplit8K(SRNT.ReceiverID, ',') AS Split       
            INNER JOIN       
                UserMaster UM WITH (NOLOCK) ON Split.Item = CAST(UM.UserID AS NVARCHAR)      
            WHERE       
                SRNT.CommentbyDirector IS NOT NULL       
                AND SRNT.SelectionID = @SelectionID      
        ),      
        DistinctReceivers AS (      
            SELECT       
                SenderID,      
                BillRateFromClient,       
                PayRateToCandidate,      
                CommentbyDirector,      
                ReceiverName,      
    ActionDateTime      
            FROM       
                ReceiverSplit      
            GROUP BY       
                SenderID, BillRateFromClient, PayRateToCandidate, CommentbyDirector, ReceiverName , ActionDateTime      
        )      
        INSERT INTO @ResultTable (SenderName, ReceiverNames, BillRateFromClient, PayRateToCandidate, CommentbyDirector , ActionDateTime)      
        SELECT       
            SenderUM.DisplayUserName AS SenderName,       
            STRING_AGG(DR.ReceiverName, ', ') AS ReceiverNames,       
            DR.BillRateFromClient,       
            DR.PayRateToCandidate,      
            DR.CommentbyDirector,      
          DR.ActionDateTime      
        FROM       
            DistinctReceivers DR      
        LEFT JOIN       
            UserMaster AS SenderUM WITH (NOLOCK) ON DR.SenderID = SenderUM.UserID      
        GROUP BY       
            SenderUM.DisplayUserName, DR.BillRateFromClient, DR.PayRateToCandidate, DR.CommentbyDirector , DR.ActionDateTime;      
      
        SELECT * FROM @ResultTable;      
    END TRY      
    BEGIN CATCH      
        EXEC uspErrorHandling;        
    END CATCH      
END;

GO

