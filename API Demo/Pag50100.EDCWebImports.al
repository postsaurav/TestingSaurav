page 50100 "EDC Web Imports"
{
    ApplicationArea = All;
    Caption = 'EDC Web Imports';
    PageType = List;
    SourceTable = "EDC Web Import";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Id; Rec.Id)
                {
                    ToolTip = 'Specifies the value of the Id field.';
                }
                field(Name; Rec.Name)
                {
                    ToolTip = 'Specifies the value of the Name field.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportFromWeb)
            {
                Image = Web;
                Caption = 'Import from Web';
                trigger OnAction()
                var
                    HttpRequest: HttpRequestMessage;
                    Response: HttpResponseMessage;
                begin
                    CreateRequest(HttpRequest);
                    SendRequest(HttpRequest, Response);
                    AnalyzeandProcessResponse(Response);
                    //HttpRequest.Content
                    //HttpRequest.Method
                    //HttpRequest.SetRequestUri()
                end;
            }
        }
        area(Promoted)
        {
            actionref(ImportFromweb_ref; ImportFromweb) { }
        }
    }

    local procedure CreateRequest(var HttpRequest: HttpRequestMessage)
    var
        HttpMethod: enum "Http Method";
    begin
        //HttpRequest.Content
        HttpRequest.Method := Format(HttpMethod::GET);
        HttpRequest.SetRequestUri('https://api.restful-api.dev/objects');
    end;

    local procedure SendRequest(var HttpRequest: HttpRequestMessage; var Response: HttpResponseMessage)
    var
        HttpClient: HttpClient;
    begin
        if not HttpClient.Send(HttpRequest, Response) then
            Error('Failed to send HTTP request.');
    end;

    local procedure AnalyzeandProcessResponse(var Response: HttpResponseMessage)
    var
        OutputString: Text;
        CurrentObject: JsonObject;
        ResponseArray: JsonArray;
        CurrentObjectToken: JsonToken;
        passedId: Integer;
        passedName: Text;
    begin
        if not Response.IsSuccessStatusCode then
            Error('HTTP request failed with status code: %1', Response.ReasonPhrase);

        Response.Content.ReadAs(OutputString);

        ResponseArray.ReadFrom(OutputString);

        foreach CurrentObjectToken in ResponseArray do begin
            CurrentObject := CurrentObjectToken.AsObject();
            passedId := CurrentObject.GetInteger('id');
            passedName := CurrentObject.GetText('name');
            InsertrecordInTable(passedId, passedName);
        end;
    end;

    local procedure InsertrecordInTable(passedId: Integer; passedName: Text)
    var
        EDCWebImportRecord: Record "EDC Web Import";
    begin
        If EDCWebImportRecord.Get(passedId) then
            exit; // Record already exists, skip insertion
        EDCWebImportRecord.Id := passedId;
        EDCWebImportRecord.Name := CopyStr(passedName, 1, MaxStrLen(EDCWebImportRecord.Name));
        EDCWebImportRecord.Insert();
    end;
}
